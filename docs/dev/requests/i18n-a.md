# Requests from i18n-a (function messages, first half)

## Done (approved by the coordinator, same change on main)

`lib/l10n/l10n.dart` exports `DateFormat`/`NumberFormat` (intl) and
`rich.dart`. A `.fn.dart` is a `part of` its generated module and cannot
import, so it sees only what `l10n.dart` exports; without this no port could
return a `RichMsg` or format a date. Committed on this branch as its own
commit ("i18n-a: export intl DateFormat/NumberFormat and rich.dart from
l10n.dart").

No other changes outside the `.fn.dart` files are needed.
