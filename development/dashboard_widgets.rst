Dashboard Widgets
#################

Dashboard widgets are declared with YAML manifest files in
:file:`/usr/share/openmediavault/workbench/dashboard.d`. No JavaScript or
TypeScript is needed; the |webui| renders generic widget components from the
manifest configuration.

The TypeScript models in the |omv| repository are the authoritative property
reference. They are type-checked and documented with comments, so this page
focuses on the overall structure, data flow and rules that are not obvious from
a single model:

- `Dashboard widget configuration <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/workbench/src/app/core/components/dashboard/models/dashboard-widget-config.model.ts>`_
  for common properties, widget types, data sources and live charts.
- `DataStore <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/workbench/src/app/shared/models/data-store.type.ts>`_
  and
  `Constraints <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/workbench/src/app/shared/models/constraint.type.ts>`_
  for loading, transforming, filtering and sorting lists.
- `Datatable columns <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/workbench/src/app/shared/models/datatable-column.type.ts>`_
  for table columns.
- `Template filters <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/workbench/src/app/functions.helper.ts>`_
  for Nunjucks filters available in templates.
- `Shipped widgets <https://github.com/openmediavault/openmediavault/tree/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d>`_
  for working examples of every widget type.

.. note::

    Top-level ``dataSource`` was introduced in |omv| 8.10.0. Plugins that
    use it must depend on ``openmediavault (>= 8.10.0)`` in
    :file:`debian/control`. See :ref:`dashboard_legacy_config` for the
    deprecated ``<type>.request`` and ``<type>.store`` properties.

Manifest structure
==================

.. code-block:: YAML

    version: "1.0"
    type: dashboard-widget
    data:
      id: 9984d6cc-741b-4fda-85bf-fc6471a61e97
      type: chart
      title: _("CPU Utilization")
      description: _("Displays the current CPU utilization.")
      permissions:
        role:
          - admin
      reloadPeriod: 5000
      dataSource:
        kind: request
        service: System
        method: getCpuStats
      chart:
        ...

The ``data`` object supports the following top-level properties:

``id``
    A unique UUIDv4 (generate with ``uuidgen``). It identifies the widget in
    dashboard settings and persists per-user state such as datatable sort order
    or live chart entity selection. Never change the ID of a released widget.

``type``
    One of ``chart``, ``datatable``, ``grid``, ``livechart``, ``rrd``,
    ``text`` or ``value``. The internal types ``system-information`` and
    ``filesystems-status`` belong to |omv| and are not intended for plugins.

``title`` / ``description``
    Required widget title and optional description. Wrap user-visible strings
    in ``_()`` for translation.

``permissions``
    Roles allowed to see the widget (``admin``, ``user``). Widgets that do not
    match the logged-in user are hidden.

``reloadPeriod``
    Polling interval in milliseconds. ``0`` disables automatic reloading.
    Ignored for ``service`` data sources because data is pushed by the service.

``hideTitle``
    Set to ``true`` to hide the card header title.

``dataSource``
    Data source configuration, see `Data sources`_.

``i18n``
    List of ``_()`` strings used only inside templates, see
    `Templates and translations`_.

``chart``, ``datatable``, ``grid``, ``livechart``, ``rrd``, ``text``, ``value``
    Type-specific configuration matching ``type``.

Widget types
============

===========  ==============================  ====================================
Widget type  Supported data sources          Purpose
===========  ==============================  ====================================
chart        ``request``, ``service``        Doughnut or gauge chart of one object
datatable    ``datastore``                   Table for a list of items
grid         ``datastore``                   Tiles for a list of items
livechart    ``request``, ``service``,       Live line chart with history
             ``datastore``
rrd          ``none``                        RRD graph image
text         ``request``, ``service``        Sanitized HTML text
value        ``request``, ``service``        Icon, title and value
===========  ==============================  ====================================

Notes and examples per type:

- ``chart``: ``advanced-doughnut`` and ``advanced-gauge`` add a side panel with
  entry values. Examples:
  `cpu.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/cpu.yaml>`_,
  `memory.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/memory.yaml>`_,
  `load_avg.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/load_avg.yaml>`_.
- ``datatable``: Sort order is stored per user and widget ID. Supports template
  cells and built-in cell templates like ``progressBar`` and ``checkIcon``.
  Example:
  `file_systems.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/file_systems.yaml>`_.
- ``grid``: Item properties (title, content, tooltip, class, icon, URL) are
  templates rendered with the item data; HTML in ``title`` and ``content`` is
  sanitized. Examples:
  `services_status.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/services_status.yaml>`_,
  `network_interfaces_grid.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/network_interfaces_grid.yaml>`_.
- ``livechart``: History is kept in browser memory while the widget is open
  and is not persisted. A ``request`` or ``service`` source shows one entity; a
  ``datastore`` source shows a list of entities and requires ``keyProp``.
  ``kind: counter`` computes per-second rates and ``kind: ratio`` computes the
  ratio of two counter deltas; both need two readings before drawing a point
  and turn counter resets into gaps. With ``selection.mode: auto``, entities are
  ranked by activity with hysteresis; ``selectable: true`` lets the user
  override the selection (stored per user and widget ID). Examples:
  `cpu_memory_live.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/cpu_memory_live.yaml>`_,
  `disk_io_live.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/disk_io_live.yaml>`_,
  `network_traffic_live.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/network_traffic_live.yaml>`_.
- ``rrd``: Reloads an RRD graph image from the ``Rrd`` RPC service every
  ``reloadPeriod`` milliseconds. Example:
  `cpu_rrd.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/cpu_rrd.yaml>`_.
- ``text``: Renders the response directly as sanitized HTML.
- ``value``: Hides the card title by default. Title, value and optional URL
  are templates rendered with the response. Examples:
  `system_time.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/system_time.yaml>`_,
  `system_updates.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault/usr/share/openmediavault/workbench/dashboard.d/system_updates.yaml>`_.

Data sources
============

``request``
    Polls one RPC every ``reloadPeriod`` milliseconds. Set ``task: true`` for
    long-running background RPCs (e.g. ``*Bg``). Optional ``transform`` adds or
    overwrites fields on a copy of the response using templates.

``service``
    Subscribes to data already polled by a |webui| service. Currently only
    ``name: system-information`` is available (``System.getInformation``,
    polled every 5 seconds; keeps showing the last data on errors). Prefer this
    over an own ``System.getInformation`` request to avoid duplicate RPCs.
    Supports ``transform`` like ``request``.

``datastore``
    Loads and processes a list of items using a ``DataStore`` (via ``proxy``,
    ``url`` or inline ``data``). Items are processed in this order: normalize
    plain objects/arrays, ``assign``, ``transform``, ``filters``, ``uniqBy``,
    ``sorters``, ``itemTemplates``. Use ``itemTemplates`` when an RPC returns a
    flat key/value object that should be mapped to a list of items, see
    `nut-info.yaml <https://github.com/openmediavault/openmediavault/blob/master/deb/openmediavault-nut/usr/share/openmediavault/workbench/dashboard.d/nut-info.yaml>`_.

``none``
    Loads no data and only triggers a refresh every ``reloadPeriod``
    milliseconds. Default for ``rrd`` widgets.

.. _dashboard_legacy_config:

Legacy configuration
--------------------

The properties ``chart.request``, ``text.request``, ``value.request``,
``grid.store`` and ``datatable.store`` are deprecated. The |webui| still
converts them to ``dataSource`` at load time so existing plugins continue to
work, but new plugins must use top-level ``dataSource``.

Templates and translations
==========================

String fields are rendered with
`Nunjucks <https://mozilla.github.io/nunjucks/>`_ using Jinja2-compatible
syntax and the filters in ``functions.helper.ts``.

The template context depends on the field:

- Value formatters (``chart.label.formatterConfig``, ``livechart.series[].value``,
  ``livechart.chart.ticks.value``) receive ``{ value }``.
- Item and response templates (``grid.item.*``, ``value.*``,
  ``livechart.subTitle``, ``livechart.series[].text``, ``transform``,
  ``itemTemplates``) receive the item or RPC response object.

Strings inside templates cannot be extracted automatically by the i18n tools.
List them with ``_()`` under ``i18n`` and translate them with the ``translate``
filter. The ``i18n`` property is stripped from the generated JSON file.

.. code-block:: YAML

    i18n:
      - _("Running")
      - _("Not running")
    grid:
      item:
        tooltip: '{% if running %}{{ "Running" | translate }}{% else %}{{ "Not running" | translate }}{% endif %}'

Building and debugging
======================

Run ``omv-mkworkbench dashboard`` (also part of ``omv-mkworkbench all``) after
adding or editing a manifest. It validates all manifests, aborts on errors and
writes :file:`/var/www/openmediavault/assets/dashboard-widget-config.json`.

New widgets only appear on the dashboard after enabling them in the dashboard
settings. If a widget does not behave as expected, inspect the generated JSON
file and the browser developer tools.
