Users
#####

The user management in |omv| is provided by the user management of the
operating system on which it is running.

However, |omv| also maintains control over these users, **so management is a team effort**
between the Debian operating system and the internal database of |omv|.

Users that are managed via the |webui| are so-called *non-system users*.
This type of users are identified by their *UID*, which is in a specific
range, usually between 1000 and 60000. The same applies to
*non-system groups* that are managed via the |webui|. They are identified
by their *GID* which is usually in the range from 1000 to 60000.
Check ``/etc/login.defs`` for more information.

The **Users** management section in the |webui| is divided into three
subsections: ``Settings``, ``Users`` and ``Groups``.

Users can log into the |webui| to see their own profile information. The
administrator can prohibit this behaviour for each user individually.


Settings
========

User home directory
-------------------

Due to the nature explained, users are supposed to have their own private place for
files that is called "*home*", depending on the type of service, automatically becomes
a personal private shared location.

You can optionally select a |sf| as root for the *home* directories of all non-system users.

If *User home directory* is disabled and a new user is created, the following happens:

  * No home directory will be created and assigned to the user

If *User home directory* is enabled and a new user is created, the following happens:

  * A home directory will be created in the selected |sf| and assigned to the user
  * The "skel" templates from Debian will applied to the new home directory

If *User home directory* is enabled, the following actions will be performed on existing users:

  * The home directory path will be updated for all existing non-system users.
  * The previous home directory content will NOT be moved to the new location. This has to be done manually.

If *User home directory* is disabled, the following actions will be performed on existing users:

  * The home directory will be unset for all existing non-system users.
  * The home directory content will NOT be deleted.


User
====

This page lists all non-system users and allows you to *Create* or *Edit*
those users as well as their |sf| *Permissions*. There is also a special
option that allows you to *Import* multiple users at once.

Create
------

This page is intended for creating a new user. The following form fields are available:

Name
    This must be only numbers and letters. Its the "username" of the login credentials
    and must be all lowercase to avoid confusion.

.. warning::
    User and group names are case sensitive in Linux, but some services (e.g. SMB/CIFS) are not. Do not create names that differ only in case (e.g. ``aurelius`` and ``Aurelius``), they may be treated as the same account by those services.

Password
    This field will provide the password of the user.

Shell
    The shell is only used for remote access to interact with the server.
    By default the form will offers :command:`/usr/bin/sh` shell, but is recommended usage of
    the :command:`/usr/bin/nologin` shell to prevent local and remote console access.

Groups
    This field allows to add or remove users from specific groups. Groups are the means of access
    for multiple users to multiple shared resources.

    Some groups only affect the system (as of Linux), others are specific to the |omv| system.
    By default all users created using the |webui| are added to the ``users`` group (``gid=100``).

SSH public keys
    Add or remove :doc:`public SSH keys </administration/services/ssh>` for granting remote access for users.

Disallow account modification
    Disallow the user to modify their own account information.

Tags
    Specify tags to categorize the user.


Import
------

Designed for bulk user creation. The user data must be entered as CSV data.
An example is prepared as a comment.

Those fields are the same as the form of the *Create* user page.

The field of *UID* must be numeric and must be in the range from 1000 to 60000 (check ``/etc/login.defs`` for more information).

Example data::

    # <name>;<uid>;<tags>;<email>;<password>;<shell>;<group,group,...>;<disallowusermod>
    user1;1001;user1;user1@myserver.com;password1;/bin/bash;sudo;1
    user2;1002;user2;user2@my.com;password2;/bin/sh;;0
    user3;1003;user3;user3@example.com;password3;/bin/false;;1
    user4;1004;user4;user4@test.com;password4;;;1

Edit
----

Here you can modify the user information, the fields are the same as the form of the *Create* user page.

Shared Folder Permissions
-------------------------

This section allows you to define a user's access rights to each |sf|. These permissions are used by services like SMB/CIFS or FTP to configure access at the service level. This provides a different layer of control than filesystem permissions. For a user to have access, the permissions must be sufficient on both the service level and the filesystem level.

The available access levels are:

- **Read/Write**: The user can view and modify the contents of the shared folder.
- **Read-only**: The user can only view the contents of the shared folder.
- **No access**: The user cannot access the shared folder through the services.

.. note::
    For more advanced control over filesystem permissions, please refer to the :ref:`Access Control List (ACL) <access-control-list-acl>` section in the :doc:`shared folders </administration/storage/sharedfolders>` documentation.


Group
=====

This page lists all non-system groups and allows you to *Create* or *Edit* those groups as well as their |sf| *Permissions*. There is also a special option that allows you to *Import* multiple groups at once.


Create
------

This page is intended for creating a new group. The following form fields are available:

Name
    This must be only numbers and letters.

Members
    This field allows to add or remove users for this group.

Import
------

Designed for bulk group creation. The group data must be entered as CSV data.
An example is prepared as a comment.

Those fields are the same as the form of the *Create* group page.

The field of *GID* must be numeric and must be in the range from 1000 to 60000 (check ``/etc/login.defs`` for more information).

Edit
----

Here you can modify the group information, the fields are the same as the form of the *Create* group page.

Shared Folder Permissions
-------------------------

This section allows you to define a group's access rights to each |sf|. These permissions are used by services like SMB/CIFS or FTP to configure access at the service level. This provides a different layer of control than filesystem permissions. For a user to have access, the permissions must be sufficient on both the service level and the filesystem level.

The available access levels are:

- **Read/Write**: Group members can view and modify the contents of the shared folder.
- **Read-only**: Group members can only view the contents of the shared folder.
- **No access**: Group members cannot access the shared folder through the services.

.. note::
    For more advanced control over filesystem permissions, please refer to the :ref:`Access Control List (ACL) <access-control-list-acl>` section in the :doc:`shared folders </administration/storage/sharedfolders>` documentation.


.. _webgui_admin_account:

Additional Workbench Administrator
==================================

The |omv| |webui| is called *Workbench*. The default Workbench
administrator is the ``admin`` system account created by the |omv| package. It
has no home directory, uses ``/usr/sbin/nologin`` as its shell and is a member
of the ``openmediavault-admin`` system group. Being a system account, it is not
listed on the *Users* page and can neither be edited nor deleted there.

Every user that is a member of the ``openmediavault-admin`` group gets full
administrator permissions in the Workbench. To create an alternative
administrator account:

#. Change the password of the default ``admin`` account if you have not done
   so already.
#. Open ``Users > Users`` and select *Create*.
#. Enter a name and a password. Keep the shell at ``/usr/sbin/nologin`` unless
   the account needs SSH access.
#. Under *Groups* add the group ``openmediavault-admin``. This is a system
   group and therefore not listed on the *Groups* page, but it can still be
   assigned to users.
#. Optionally add SSH public keys if remote access is required.
#. Save the user and apply the pending configuration changes.
#. Log in with the new account in a separate browser session and verify that
   you have full administrator access.

.. warning::

    Members of the ``openmediavault-admin`` group have full administrator
    access to the Workbench. Protect the credentials of such accounts accordingly.

To grant administrator permissions to an existing non-system user, add the
``openmediavault-admin`` group to the user via *Edit* and log out and back in
afterwards.

.. note::

    Do not delete or rename the default ``admin`` account. Several components
    rely on it, so keep it as a fallback. If you want to disable its web login,
    do so only after successfully testing the new administrator account::

        usermod --lock admin

    It can be re-enabled with::

        usermod --unlock admin

    Do not create administrator accounts directly with :command:`useradd` on
    the command line, see :ref:`Manual management <manual_user_management>`.

Technical details
=================

When a user is created |omv| backend executes :command:`useradd` in non-interactive
mode with all the information passed from the form fields. This command is responsible for creating an
entry in :file:`/etc/passwd` and a hashed password in :file:`/etc/shadow`.

The |omv| backend monitors all database changes to users to allow other services to react to these changes.
This ensures, for example, that the *Samba* user database is updated when a user password is changed.

.. attention::

    - The user profile information (except password) is also stored in the
      internal |omv| database, along with the public keys.
    - A non-privileged user can become a |webui| administrator by adding them
      to the ``openmediavault-admin`` group. See :ref:`Additional Workbench
      Administrator <webgui_admin_account>`.

.. _manual_user_management:

Manual management
-----------------

If a user is created via the |webui|, no corresponding group with the name of the user is created.

A user created in terminal by the :command:`useradd` command will not be in the |omv| internal
database. This causes trouble with some services, by example *Samba*, as there is no
user/password entry in the ``tdbsam`` database of *Samba*.

To synchronize users or groups that have not been created in the |webui|, simply
perform an *Edit* action and change the password or membership.

Shared home directories
-----------------------

If *User Home directory* is enabled and configured properly, then the home directories can be shared by some services as well, e.g. *Samba* and *FTP*.
