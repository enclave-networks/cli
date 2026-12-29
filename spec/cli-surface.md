# CLI surface

`enclave-cli` drives the Enclave Management API and the Enclave Partner API through `Enclave.Sdk.Api`. This file lists the commands and the behaviour they share.

## Who it is for

`enclave-cli` is for programs that automate Enclave, and for the people who read those programs' calls to it: the command line and what it printed, in a transcript or a log. Every choice of input and output is made for that reader, provided the calling program still gets what it needs: JSON it can parse, exit codes it can branch on, and no prompts. A choice that serves neither the calling program nor the reader is not made.

## Shape and naming

`enclave-cli <noun> <verb> [arguments] [options]`

- A command is a noun and a verb: `system list`, `policy create`. A noun's own parts take a hyphenated verb in place of another level: `dns create-hostname`, `org remove-user`, `partner customer add-admin`. `partner customer` is the one second-level noun, since customers have a full set of verbs of their own.
- Nouns are singular. Most commands act on one item (`policy delete <policy>`), and singular reads correctly there. A plural name is accepted as a hidden alias (`systems list` runs `system list`), so a guess works; help and `commands` show the singular name only.
- Nouns use the same verbs wherever the API supports them: `list`, `show`, `create`, `update`, `delete`, `enable`, `disable`. Other verbs take the API's name: `revoke`, `approve`, `decline`, `convert`, `invite`.
- A flag is named for what it does, in plain words: `--auto-approve` sets `ApprovalMode`, `--uses` sets `UsesRemaining`, `--ephemeral` sets `Type`. Where an API field name already reads plainly, the flag keeps it (`--notes` sets `Notes`), shortened where it is long: `--senders` sets `SenderTags`, `--receivers` sets `ReceiverTags`, `--trust` sets `SenderTrustRequirements`.

Where a command acts:

- Top-level nouns (`system` to `log`) act within the organisation in use. This is the common case, so it gets the shortest commands.
- `org` covers the organisation's own settings, users and invites.
- `partner` covers everything the partner owns, including its customers.

## Commands

Each command has a user-facing reference page under `docs/commands/`, named for its command words (for example, `docs/commands/system/approve.md`). The [command index](../docs/commands/README.md) links to every page. The repository README links to the index. These pages explain use, examples and output; this specification remains the source for command behaviour.

```
enclave-cli
├── login                                       save a personal access token and a default organisation
├── logout                                      delete the saved credentials file
├── status                                      token source, organisation and partner in use, your role
├── org
│   ├── list
│   ├── use <name> | --id <orgId>
│   ├── show
│   ├── update
│   ├── list-users
│   ├── remove-user <email> | --id <accountId>
│   ├── list-invites
│   ├── invite <email>
│   └── cancel-invite <email>
├── partner
│   └── customer
│       ├── list
│       ├── show <customer>
│       ├── create <name>
│       ├── update <customer>
│       ├── convert <customer>                  convert the customer to paid
│       ├── list-admins <customer>
│       ├── add-admin <customer> --user-id <accountId>
│       ├── remove-admin <customer> --user <email> | --user-id <accountId>
│       ├── list-invites <customer>
│       ├── invite <customer> --email <email>
│       ├── cancel-invite <customer> --email <email>
│       ├── enable-auto-sync <customer>
│       └── disable-auto-sync <customer>
├── system                                      --pending: systems waiting for approval
│   ├── list
│   ├── show <systemId>
│   ├── update <systemId>
│   ├── approve <systemId...>
│   ├── decline <systemId...>
│   ├── enable <systemId...>
│   ├── disable <systemId...>
│   └── revoke <systemId...>
├── key                                         enrolment keys
│   ├── list
│   ├── show <key>
│   ├── create <description>
│   ├── update <key>
│   ├── enable <key...>
│   ├── disable <key...>
│   └── delete <key...>
├── policy
│   ├── list
│   ├── show <policy>
│   ├── create <description>
│   ├── update <policy>
│   ├── enable <policy...>
│   ├── disable <policy...>
│   └── delete <policy...>
├── tag
│   ├── list
│   ├── show <tag>
│   ├── set <tag>
│   └── delete <tag...>
├── dns
│   ├── show                                    the organisation's DNS summary
│   ├── list-zones
│   ├── show-zone <zone>
│   ├── create-zone <zone>
│   ├── update-zone <zone>
│   ├── delete-zone <zone>
│   ├── list-hostnames
│   ├── show-hostname <hostname>
│   ├── create-hostname <hostname>
│   ├── update-hostname <hostname>
│   └── delete-hostname <hostname...>
├── trust                                       trust requirements
│   ├── list
│   ├── show <trust>
│   ├── create <description>
│   ├── update <trust>
│   └── delete <trust...>
├── log                                         the organisation's activity log
└── commands [<command words>...]               every command, option, value and error code, as JSON;
                                                --search-keys adds a list's search keys from the API
```

- A customer is an organisation. `<customer>` is its name, or `--org-id <orgId>` gives its organisation ID, the only ID a customer has (portal `CustomersController.cs` reads the customer ID as an `OrganisationGuid`). Anything else a partner customer command needs is a named option (`--user`, `--user-id`, `--email`).
- Positional arguments are names, email addresses, hostnames and tag names, and system IDs, since systems have no names. Every other ID goes after an option: `--id` gives the ID of the command's own item. Every other item has a pair of options: `--<item>` takes its name (an email address for a user) and `--<item>-id` takes its ID: `--org`/`--org-id`, `--user`/`--user-id`, `--key`/`--key-id`, `--zone`/`--zone-id`, `--trust`/`--trust-id`, and `--partner-id` (partners are given by ID only). The option decides how its value is read, and the CLI never inspects a value to guess its type: `--key 12` is a key described "12", `--key-id 12` is key 12, and `--user-id` takes only a GUID. Nothing in `42` or a GUID says what it identifies, so the option name does.
- `<key>`, `<policy>`, `<trust>`, `<zone>` and `<hostname>` are names: a description, a zone's name, a full hostname. `--id 42` gives the ID instead, and `--id 42,43,57` several.
- `--pending` on `system list`, `show` and `update` acts on systems waiting for approval, which the API keeps apart from enrolled systems (`unapproved-systems`). `approve` and `decline` act on those systems only.
- A hostname is written in full, `db.internal`, and its zone is the zone its name ends in. Zones are named, `internal`; IDs work too.

## Command options

| Command | Options |
|---|---|
| `org update` | `--name`, `--website`, `--phone` |
| `system list` | `--filter <text>`, `--tag a,b`, `--state connected\|disconnected`, `--os windows\|linux\|mac`, `--type general\|ephemeral`, `--gateway`, `--key <name>`, `--key-id <id>`, `--not-seen-for <duration>`, `--duplicates`, `--include-disabled`, `--sort` |
| `system update` | `--description`, `--notes`, `--set-tags a,b`, `--add-tags a,b`, `--remove-tags a,b`, `--enable-gateway-for <subnet>[=<label>]` (repeatable), `--disable-gateway` |
| `system enable` | `--for <duration>` or `--until <time>`, `--then disable\|revoke` |
| `key enable`, `policy enable` | `--for <duration>` or `--until <time>`, `--then disable\|delete` |
| `system list --pending` | `--filter <text>`, `--tag a,b`, `--key <name>`, `--key-id <id>`, `--waiting-for <duration>`, `--sort` |
| `system update --pending` | `--description`, `--notes`, `--set-tags a,b`, `--add-tags a,b`, `--remove-tags a,b` |
| `key list` | `--filter <text>`, `--tag a,b`, `--approval automatic\|manual`, `--state enabled\|disabled\|no-uses`, `--include-disabled`, `--sort` |
| `key create <description>` | `--ephemeral`, `--auto-approve`, `--uses <n>`, `--tags a,b`, `--allow-ip <range>[=<label>]` (repeatable), `--keep-disconnected <duration>`, `--for <duration>` or `--until <time>`, `--then disable\|delete`, `--notes` |
| `key update` | `--description`, `--notes`, `--auto-approve`, `--require-approval`, `--uses <n>`, `--set-tags a,b`, `--add-tags a,b`, `--remove-tags a,b`, `--set-allow-ip <range>[=<label>]` (repeatable), `--keep-disconnected <duration>` |
| `policy list` | `--filter <text>`, `--tag a,b`, `--state enabled\|disabled`, `--include-disabled`, `--sort` |
| `policy create <description>` | `--senders a,b`, `--receivers a,b`, `--acl <protocol>[:<ports>][=<label>]` (repeatable), `--trust <name>,...`, `--trust-id <id>,...`, `--gateway <systemId>:<route>,...` (repeatable), `--mode balanced\|ordered\|geographic`, `--subnet-filter <range>[=<label>]` (repeatable), `--active-hours <hours>`, `--for <duration>` or `--until <time>`, `--then disable\|delete`, `--notes`, `--disabled` |
| `policy update` | `--description`, `--notes`, `--set-senders a,b`, `--set-receivers a,b`, `--set-acl <protocol>[:<ports>][=<label>]` (repeatable), `--set-trust <name>,...`, `--set-trust-id <id>,...`, `--set-gateway <systemId>:<route>,...` (repeatable), `--mode balanced\|ordered\|geographic`, `--set-subnet-filter <range>[=<label>]` (repeatable), `--set-active-hours <hours>` |
| `trust list` | `--filter <text>`, `--type user-auth\|public-ip`, `--sort` |
| `trust create <description>` | `--notes`; a sign-in requirement: `--authority portal\|azure\|google\|okta\|jumpcloud\|duo\|oidc`, `--tenant <id>` (azure), `--authority-uri <url>` and `--client-id <id>` (okta, jumpcloud, duo, oidc; both required), `--audience <value>` (same 4), `--claim <claim>=<value>` (repeatable); a public IP requirement: `--allow-ip <range>[=<label>]`, `--block-ip <range>[=<label>]`, `--allow-country <code>[=<label>]`, `--block-country <code>[=<label>]` (each repeatable) |
| `trust update` | `--description`, `--notes`, and the create flags for its type with a `--set-` prefix (`--set-claim`, `--set-allow-ip`, ...). Each replaces only the conditions of its own kind: `--set-allow-country` replaces the allowed countries and leaves the IP ranges and blocked countries as they are. It does not change a requirement's authority: to change the authority, create a new requirement and delete the old one. |
| `tag list` | `--filter <text>`, `--sort` |
| `tag set` | `--name <new>`, `--colour`, `--trust <name>,...`, `--trust-id <id>,...`, `--notes` |
| `dns create-zone` | `--auto-dns-tags a,b`, `--notes` |
| `dns update-zone` | `--name`, `--set-auto-dns-tags a,b`, `--notes` |
| `dns list-hostnames` | `--zone <name>`, `--zone-id <id>`, `--filter <text>` |
| `dns create-hostname` | `--tags a,b`, `--systems id,id`, `--notes` |
| `dns update-hostname` | `--name`, `--set-tags a,b`, `--add-tags a,b`, `--remove-tags a,b`, `--set-systems id,id`, `--notes` |
| `partner customer create <name>` | `--owner <email>`, `--domain <domain>`, `--contact <name>`, `--systems <n>`, `--gateways <n>`, `--industry-discount`, `--hard-limit`, `--auto-sync` |
| `partner customer update` | `--name`, `--contact <name>`, `--systems <n>`, `--gateways <n>`, `--industry-discount` or `--no-industry-discount`, `--hard-limit` or `--no-hard-limit` |
| `partner customer convert` | `--billing-months 1\|12\|24\|36` (required) |
| `log` | `--limit <n>`, `--since <when>`, `--until <when>`, `--user <email>`, `--level information\|warning\|error`, `--filter <text>` |
| `commands` | `--search-keys` (on `system list`, `key list`, `policy list`, `tag list`), `--pending` (with `--search-keys` on `system list`) |

- `--acl` takes a protocol (`any`, `tcp`, `udp`, `icmp`) and, for TCP and UDP, a port or range: `tcp:5432`, `udp:53`, `tcp:8000-8100`. `policy create` requires at least one `--acl`, and `--acl any` allows every protocol, so the command always states what traffic the policy allows. The API accepts a policy with no ACLs, and the agent then allows no traffic through it (fabric `StateTracker.cs`; the API reports such a policy as `InactiveNoAcls`, portal `PolicyModelExtensions.cs`).
- `--gateway GW001:10.0.0.0/16,10.1.0.0/16` makes a gateway policy: the senders reach those routes through system GW001. `--subnet-filter` narrows the addresses they may reach through it; it is the portal's "Subnet filter" (portal-spa `policies.json`) and the API's `gatewayAllowedIpRanges`. It applies to gateway policies only: without `--gateway` it exits 2, since the API accepts allowed ranges on gateway policies only (portal `PolicyCreateModelValidator.cs`). The API sets no limit on how many there are. `--gateway` and `--receivers` together exit 2. The CLI sends the traffic direction `exit`, the only one the API accepts (portal `PolicyCreateModelValidator.cs` rejects `entry`).
- `--mode` decides which of several gateways carries a system's traffic. The values are the API's `GatewayPriority` values (sdk `Enclave.Sdk.Network/NetworkPolicy/GatewayPriorityType.cs`, which the API uses; portal-spa `types/api.ts`):

  | Value | Gateway used |
  |---|---|
  | `balanced` | whichever connects first, which spreads systems across the gateways |
  | `ordered` | the first in the order the `--gateway` flags are given that is online; the others are standbys |
  | `geographic` | the one closest to the system |

  Without the flag the CLI sends `balanced`. `--mode` applies to gateway policies only: on `policy create` without `--gateway` it exits 2.
- `--enable-gateway-for 10.0.0.0/16 --enable-gateway-for 10.1.0.0/16` makes the system a gateway for those subnets, replacing any it had; `--disable-gateway` stops it acting as one. As in the portal, it replaces the routes a user entered and keeps the subnets the system found itself (`userEntered: false`). It sends new routes with `userEntered: true` and weight 0, and a route that stays keeps its weight (portal-spa `redux/reducers/app/detailTab/systems.ts`). Both flags together exit 2.
- `--subnet-filter`, `--allow-ip`, `--block-ip`, `--allow-country`, `--block-country`, `--acl` and `--enable-gateway-for` take an optional label after `=`, which the API stores with each entry: `--subnet-filter "104.47.0.0/17=Exchange Online"`. The label is sent as the entry's `description` (`gatewayAllowedIpRanges`, `ipConstraints`, `acls`, trust requirement `conditions`) or `name` (`gatewayRoutes`). The CLI splits at the first `=`, which no range, country code, ACL or subnet contains, so a label can itself contain `=`. These flags are repeated, never comma lists, since a label can contain a comma.
- A flag that replaces a list keeps the label of every entry that stays: `--set-subnet-filter 104.47.0.0/17` on a policy that already has that range labelled "Exchange Online" keeps the label. A label given with the flag replaces it, and an empty one, `104.47.0.0/17=`, removes it. New entries without a label have none. Labels set in the portal survive an update from the CLI.
- `--active-hours "mon-fri 08:00-18:00 Europe/London"` takes days, a start and end time, and an IANA time zone (UTC when left out). `--set-active-hours ""` removes the restriction. A start equal to the end (`mon 08:00-08:00`, `00:00-00:00` included) exits 2: the agent counts a time as active when it is at or after the start and before the end, so such hours are never active (services `Enclave.Discover/Policy/SystemIsopActiveHoursExtensions.cs`).
- `--keep-disconnected 30m` keeps systems enrolled with an ephemeral key for that long after they disconnect. Without `--ephemeral` it exits 2; the API accepts it only on ephemeral keys (portal `EnrolmentKeyCreateValidator.cs`).
- `--for 8h` (a duration: `30m`, `8h`, `14d`) or `--until <time>` makes the change temporary. Afterwards the item is disabled; `--then revoke` (systems) or `--then delete` (keys, policies) removes it instead. `enable` and `create` both take them.
- `--until` takes an RFC 3339 time with its zone (`2026-10-09T17:30:00Z`, `2026-10-09T17:30:00-04:00`), or a time without a zone, which is read in the machine's time zone: a date and time, `2026-10-09T17:30`, or a clock time, `18:00`, meaning its next occurrence. The CLI takes the time zone from the system and has no way to set it. Formats do not follow the system locale, so a command means the same on every machine. `--since` and `--until` on `log` read times the same way, except that a clock time means its latest occurrence at or before now, since they name a time in the log's past. In the hour repeated when daylight saving ends, a clock time happens twice, and the CLI takes whichever occurrence is next, or latest on `log`: at 01:15 on the night the clocks go back from 02:00, `--until 01:30` is 15 minutes away. Output times are UTC.
- `key create` sends every setting of the key, with the portal's values: the general-purpose defaults from portal-spa `createKeyDetailsSaga.ts`, and for an ephemeral key the automatic approval and unlimited uses the portal sends (`createEnrolmentKeySaga.ts`) and its 30-minute default (`appConstants/enrolmentKeys.ts`):

  | Key | Approval | Uses | Keeps disconnected systems |
  |---|---|---|---|
  | general-purpose | required unless `--auto-approve` | unlimited unless `--uses` | not applicable |
  | `--ephemeral` | automatic | unlimited | 30 minutes unless `--keep-disconnected` |

  As in the portal, an ephemeral key always approves automatically and has unlimited uses, so `--ephemeral` with `--auto-approve` or `--uses` exits 2.
- `dns create-hostname` sends the record type `ENCLAVE`, the only type the API has (portal `DnsRecordTypeFormatConverter.cs`).
- These lists exit 2 before any call when they hold a value twice, since the API refuses them: on `policy create` and `policy update`, `--senders`, `--receivers`, `--trust` and `--trust-id`, and their `--set-` forms (portal `PolicyCreateModelValidator.cs`, `PolicyPatchModelValidator.cs`); `tag set --trust` and `--trust-id` (`TagCreateModelValidator.cs`, `TagPatchModelValidator.cs`); `system update --enable-gateway-for` given one subnet twice, with a label or without (`SystemPatchModelValidator.cs`); `dns create-hostname --tags` (`DnsRecordCreateValidator.cs`); `--auto-dns-tags` and `--set-auto-dns-tags` (`DnsZoneCreateValidator.cs`, `DnsZonePatchValidator.cs`); and `--systems` and `--set-systems`. The API upper-cases system IDs and answers 404 `no-such-system` when it finds fewer systems than it was given (`DnsRecordCreateHandler.cs`, `DnsRecordHandlerBase.cs`), so `ABCDE,abcde` names one system twice. Trust requirement names compare ignoring case, as name lookups do. The API also refuses a system's tags with a tag twice (`SystemPatchModelValidator.cs`, `UnapprovedSystemPatchModelValidator.cs`); `--set-tags`, `--add-tags` and `--remove-tags` send the list with each tag once, so a tag given twice is sent once. The API stores a repeated `--acl`, `--subnet-filter`, IP range or country, and 2 `--gateway` entries for the same system, and the CLI sends them as given.
- `trust create` takes its type from its flags: `--authority` makes a sign-in requirement, `--allow-*` and `--block-*` a public IP requirement, and flags of both kinds together exit 2.
- A public IP requirement is a list of conditions, each an IP range or a country, allowed or blocked (`{type, value, isBlocked, description}`, portal `TrustRequirementSettingsPublicIpValidator.cs`). The CLI sends `isBlocked` on every condition; the check skips an IP condition without it (services `Enclave.Discover/TrustValidators/PublicIpValidator.cs`). A system's public address must pass both checks (same file, `IsTrustRequirementMetAsync`, `IsIpValid` and `IsCountryValidAsync`):

  | Check | Passes when |
  |---|---|
  | ranges | no `--allow-ip` is given and no `--block-ip` range contains the address, or an `--allow-ip` range contains it. Where an allowed and a blocked range both contain it, the smaller range wins. |
  | countries | the address's country is not blocked, and is allowed when any `--allow-country` is given |

  The ranges are checked first, and a failed range check is not overridden by an allowed country.
- `--claim groups=<object id>` requires that claim in the user's sign-in token. Countries are ISO 3166 2-letter codes, matched ignoring case.
- Each authority takes only its own settings: `azure` takes `--tenant`; `portal` and `google` take none; `okta`, `jumpcloud`, `duo` and `oidc` require `--authority-uri` (https) and `--client-id`, and take `--audience`. A setting the authority does not take exits 2; the API refuses one for `azure` and `portal` only (portal `TrustRequirementSettingsUserAuthValidator.cs`), and stores it for the others. A setting given `""` or only white space exits 2 too: the API refuses an `--authority-uri` that is not https, and a `--client-id` or `--audience` that is empty or white space (same file, the generic authorities' rules, whose `MustHaveKeyWithValue` and `KeyNotEmptyIfSet` test with `string.IsNullOrWhiteSpace`, `DictionaryValidationExtensions.cs`), and stores a blank `--tenant`, since for `azure` it checks only which keys are present (same file, the `AzureAuthority` rule, `AllowedKeys`). On `trust update`, a `--set-` setting given only white space exits 2 the same way, and so do `--set-authority-uri ""` and `--set-client-id ""`, since the authority requires both. `--set-audience ""` and `--set-tenant ""` remove the setting, since both are optional.
- `tag set <tag>` updates the tag, and creates it when it does not exist: the API has separate create and update calls, and to a user both mean "make tag `web` look like this". It sends the update, and on a 404 sends the create. Under `--dry-run` it reads the tag instead, to show which call it would send. `--trust` replaces the tag's trust requirements. `--name` renames, so the tag must exist.
- A tag named on a system, key or policy appears in `tag list` without being created, and the API deletes it again when nothing uses it. `tag set` makes a tag permanent: it stays when nothing uses it (portal `TagsRepository.cs`: `CreateAsync` and `UpdateAsync` set `Persistent`, and `DecrementTagCounterAsync` deletes only a tag without it).
- `partner customer create` sends every field of the API's `CustomerCreateModel`, with the partner portal's values when a flag is left out (portal `Enclave.Partner.Portal.Client/Pages/AddNewCustomer.razor`, `Shared/AdminTable.razor`):

  | Flag | API field | Without the flag |
  |---|---|---|
  | `<name>` | `Name` | required |
  | `--owner <email>` | `OwnerEmail`, the user who will own the customer's organisation | null |
  | `--domain <domain>` | `Domain` | null |
  | `--contact <name>` | `ContactName` | null |
  | `--systems <n>` | `InitialSystemsCount`, at least 2 | 50 |
  | `--gateways <n>` | `InitialGatewaysCount` | 0 |
  | `--industry-discount` | `IndustryDiscount`, a request for the discount | off |
  | `--hard-limit` | `HardLimit` | off |
  | `--auto-sync` | `AdminAutoSyncIsEnabled` | off |

- `partner customer update` sets `LicensedAgentsCount` with `--systems` (at least 2) and `LicensedGatewaysCount` with `--gateways` (portal `CustomerPatchModelValidator.cs`). Auto-sync changes through `enable-auto-sync` and `disable-auto-sync`, which have their own API routes. The API answers those routes with no body (204) for a customer the partner does not have, which the CLI reports as exit 5 `not_found`, as it does a 404.
- `partner customer convert` requires `--billing-months`, one of the periods the API accepts (portal `ConvertCustomerModelValidator.cs`), so the command states the billing period it commits to; the API's default is 1.
- `log` prints the newest 100 entries, newest first; `--limit` changes the number. `--since 24h` (a duration, or a time as for `--until`) prints every entry back to then, with no limit. The API returns entries newest first (portal `ActivityLogRepository.cs`), so the CLI stops reading at the first entry older than `--since`. `--until` leaves out entries newer than that time.
- The logs API takes only a page and page size (portal `LogsRequestModel.cs`), so the CLI applies `--user`, `--level` and `--filter` to the entries it reads. `--user` matches the entry's `userName`, `--level` takes one or more levels (`--level warning,error`), and `--filter` matches text in the message. With these filters and no `--since`, `--limit` counts matching entries, and the CLI reads back until it has that many or reaches the start of the log.

## Options on every command

| Option | Applies to | Meaning |
|---|---|---|
| `--org <name>`, `--org-id <orgId>` | commands that act within an organisation, and `commands --search-keys` | the organisation to use (see "Context") |
| `--partner-id <partnerId>` | `partner` commands | the partner to use (see "Context") |
| `--dry-run` | commands that change something through the API | prints the request and sends nothing |

Option values that name an API enum (`--sort`, `--type`, `--approval`, `--then`, `--state`, `--os`, `--level`, `--mode`) take lower-case, hyphenated names (`recently-connected`, `general`, `automatic`, `revoke`), matched ignoring case. A value is renamed where the API's name does not say what it does: `--then revoke` for `Delete` on a system. JSON output keeps the API's own names. `commands` lists the allowed values.

Environment variables:

| Variable | Use |
|---|---|
| `ENCLAVE_CLI_PAT` | the personal access token; with it set, `login` isn't needed |
| `ENCLAVE_CLI_ORG`, `ENCLAVE_CLI_ORG_ID` | the organisation to use, by name or ID (see "Context") |
| `ENCLAVE_CLI_PARTNER_ID` | the partner to use (see "Context") |
| `ENCLAVE_CLI_ENV` | hidden: `staging` sends `ENCLAVE_CLI_PAT` to staging (see "Environments") |

Every variable the CLI reads starts with `ENCLAVE_CLI_`. An empty variable counts as unset.

The token comes from `ENCLAVE_CLI_PAT`, then `~/.enclave/credentials.json`. From either, and from `login`'s question, the CLI drops a byte order mark at the start and white space around the token. A token that then holds a space, a control character or a character outside ASCII exits 3 `token_invalid` before any call, with an error that names where the token came from and holds no part of it. There is no `--token` option. Arguments end up in shell history, process listings, CI logs and agent transcripts, and personal access tokens do not expire (portal `Enclave.Accounts/Controllers/Api/TokensApiController.cs` issues them with `TimeSpan.MaxValue`).

A token goes only to the environment it came with (see "Environments"). The token in `credentials.json` goes to the addresses saved beside it, `apiBaseUrl` and `partnerApiBaseUrl`, or to production's when the file names none. `ENCLAVE_CLI_PAT` goes to production, or to staging with `ENCLAVE_CLI_ENV=staging`. `ENCLAVE_CLI_ENV` without `ENCLAVE_CLI_PAT` exits 2 before any call. An address in `credentials.json` that isn't an absolute `http` or `https` URL exits 2 before any call, with an error that names the file.

While `ENCLAVE_CLI_PAT` is set, the CLI neither reads nor writes `~/.enclave`, so a CI job or agent session depends only on its own variables and options, whatever a login saved. `login`, `logout` and `org use` then exit 2 `invalid_argument`.

## Context

The organisation and the partner are chosen separately, and both can be set at once. `partner` commands use the partner; every other command that acts within an organisation uses the organisation.

Organisation:

- Precedence: `--org` or `--org-id`, then `ENCLAVE_CLI_ORG` (a name) or `ENCLAVE_CLI_ORG_ID` (an ID), then the default that `login` or `org use` saves in `credentials.json` as `defaultOrgID`, which isn't read while `ENCLAVE_CLI_PAT` is set. The environment variables let each agent session fix its organisation without writing the shared file.
- With none of these, the command looks up the token's organisations (one extra call). One organisation: it is used. Several: exit 2, with the `{ id, name }` list in the error so the caller can choose without another call.
- `login` saves the default picked from the token's organisations, or none (see "Login, logout and status").
- Names match exactly, ignoring case. A name that matches no organisation exits 5, and one that matches more than one exits 2 with the candidates.
- The default is saved as an ID only. Commands build the organisation client from it and make no lookup call.
- A lookup needs the token's `ReadOrgList` scope.

Partner:

- Precedence: `--partner-id`, then `ENCLAVE_CLI_PARTNER_ID`. No default partner is saved.
- With neither, the command exits 2 with an error naming `--partner-id` and `ENCLAVE_CLI_PARTNER_ID`.
- The partner is given by ID. Looking partners up needs the `ReadPartnerList` scope, which personal access tokens cannot carry (see "Partner API").

## Several IDs

- A command that takes several items takes any number of them: system IDs or names as arguments, or IDs as `--id 42,43,57`. `-` in place of the arguments reads a list printed by an `enclave-cli` list command from stdin and acts on its items by ID. Duplicate IDs are removed, whether given as arguments, with `--id` or through `-`.
- The list's `kind` must match the command: `system approve` and `decline` take the output of `system list --pending`, the other `system` verbs take `system list`, `key` verbs take `key list`, and so on. Any other kind, or input that is not a list, exits 2. Keys, policies, zones, hostnames and trust requirements all have integer IDs, so the kind is what stops `key list | enclave-cli policy delete -` deleting the policies that share those numbers.
- A command that accepts several IDs always makes the bulk call, also for one ID, so its output is always `{ "requested": n, "affected": m }`. The bulk calls return a count only, and bulk approve succeeds when some IDs were not approved (portal `UnapprovedSystemsController.cs`). `affected` lower than `requested` means some IDs were unknown or already in that state; the exit code is 0, so a re-run after a timeout is safe.
- The API takes at most 200 IDs per bulk call (portal `Enclave.Utilities/HardLimits.cs`, `MaxBulkIds`), so the CLI sends the IDs in the order given, in calls of 200, and adds up `requested` and `affected`. If a call fails, the CLI stops, and the error object carries `requested` and `affected` for the calls that succeeded, beside `code`. Running the command again is safe for the reason above.
- `-` given an empty list prints `{ "requested": 0, "affected": 0 }`, makes no call and exits 0, so a pipeline fed by an empty list succeeds. `--id` with no ID in it (`--id ""`, `--id ,`) names nothing and exits 2, as a command given no items does.
- `-` when stdin is a terminal exits 2. The CLI never waits for input.
- `--for` and `--until` take one item and print the updated model; the API's timed enable has no bulk form. A name given twice, in either case, is one item, since names match ignoring case. `dns delete-zone` takes one zone; the API has no bulk zone delete (portal `DnsController.cs`).
- Single-ID commands (`show`, `update`, `--for` and `--until`, `dns delete-zone`, `org remove-user`, `org cancel-invite`, and the partner customer commands) print the model and exit 5 for an unknown ID. `org invite` prints the invite the API returns.

Example, approving every system enrolled with key 12:

```
enclave-cli system list --pending --key-id 12 | enclave-cli system approve -
```

## Filters

`list` commands return every matching item: the CLI reads every page. `log` is the exception (see "Command options"). `--filter <text>` works as the portal's search box does: the text is sent as typed, so it takes the API's search syntax as well as plain words (`--filter "web tags:|prod,staging version:>2024.8.0"`), and plain words match the list's main field, such as a system's name, ID or hostname (portal-spa `ApiService.ts`; portal `BaseSearchKeyService.cs`). Lists also take one flag per search key the API defines for that resource (portal `Enclave.Configuration.Data/Modules/*/*SearchKeyService.cs`): for `system list`, `--tag`, `--state`, `--os`, `--type` and `--gateway`. The CLI adds them to the `--filter` text (`tags:web state:connected`), and they combine: `system list --tag web --state connected` lists connected systems tagged `web`. `--tag web,db` lists items with every tag given. On `policy list`, `--tag` matches sender or receiver tags (portal `PolicySearchKeyService.cs`). `--key-id` uses the API's `enrolment_key` parameter, which takes one key's ID (portal `SystemsRequestModel.cs`) and which `Enclave.Sdk.Api` passes (`ISystemsClient.GetSystemsAsync`); `--key` looks the key up by name first, then does the same. `system list`, `key list` and `policy list` leave disabled items out unless `--include-disabled` is given, as the API does when `include_disabled` is not sent (portal `PaginatedSystemsHandler.cs`, `PaginatedEnrolmentKeysHandler.cs`, `PaginatedPoliciesHandler.cs`). On `key list` and `policy list`, `--state disabled` lists disabled items without `--include-disabled`.

Flag values are written as the API's search values, which are not always the CLI's (portal `*SearchKeyService.cs`):

| Flag | Search text |
|---|---|
| `--tag a,b` | `tags:a,b` (every tag given) |
| `--state connected`, `disconnected`, `enabled`, `disabled` | `state:` and the same word |
| `--state no-uses` (keys) | `state:nouses` |
| `--os windows`, `linux`, `mac` | `os:Windows`, `os:Linux`, `os:Mac` (an exact match in the API) |
| `--type general`, `ephemeral` (systems) | `type:general`, `type:ephemeral` |
| `--gateway` | `gateway:true` |
| `--approval automatic`, `manual` (keys) | `approval:automatic`, `approval:gated` |
| `--type user-auth`, `public-ip` (trust) | `type:UserAuthentication`, `type:PublicIp` |

A value with a space is quoted (`key:"build agents"`).

`system list --not-seen-for 90d` and `system list --pending --waiting-for 7d` have no API search key, so the CLI keeps the matches from the items it reads; `total` counts the matches. `--not-seen-for` reads `lastSeen`, and a system never seen counts from when it enrolled (`enrolledAt`), so a system that has just enrolled is not removed. `--not-seen-for` never lists a connected system, whatever its `lastSeen`: a connected system is being seen now. `lastSeen` is when the discovery service last wrote the system's session (portal `SystemExtensions.cs`, services `Enclave.Discover/Discovery/PeerSessionReporter.cs`), which a system that stays connected can go long without, and the portal shows it for disconnected systems only (portal-spa `modules/Systems/Columns/Status.tsx`). So `enclave-cli system list --not-seen-for 90d | enclave-cli system revoke -` (example 14) never revokes a system that is online. The search carries `state:disconnected`, ahead of the `--filter` text, and the CLI drops any system reported `Connected`. The search is what leaves out a disabled system that is connected, which the API reports as `Disabled` (portal `SystemExtensions.cs`): `state:disconnected` matches on the session, enabled or not (`SystemSearchKeyService.cs`). A disabled system is listed only with `--include-disabled` (see above), so example 14 leaves disabled systems as they are. The API reads only the first `state:` term (`SystemSearchKeyService.cs`), so one in `--filter` does not replace it. `--state disconnected` is the same term, sent once; `--state connected` exits 2. `--waiting-for` reads `enrolledAt`.

`system list --duplicates` lists the extra copies of a machine that enrolled more than once, as happens when it is reinstalled, so `enclave-cli system list --duplicates | enclave-cli system revoke -` (example 87) revokes them. The API has no search key for it, so the CLI keeps the matches from the items it reads; `total` counts the matches. Systems are copies when their hostnames and operating systems (`platformType`) both match, ignoring case, and a system with no hostname is never listed. The operating system keeps apart the 2 systems of a machine that boots Windows and Linux under one hostname. Hostnames are not unique (see "Names and IDs"), so 2 machines on one operating system that share a hostname are copies too. In each group of copies the CLI keeps those seen most recently and lists the rest. It reads when a system was seen as `--not-seen-for` does: `lastSeen`, `enrolledAt` for a system never seen, and now for a system reported `Connected`. So a connected system is never listed, and all copies tied for most recent are kept. The other options choose the systems compared: `--tag web --duplicates` compares only systems tagged `web`, and `--include-disabled` adds disabled systems. `--not-seen-for` instead applies after the comparison, so the copy online now still counts: `--duplicates --not-seen-for 7d` (example 88) lists the copies not seen for 7 days, and its search carries no `state:disconnected`. `--state` with `--duplicates` exits 2: `--state connected` lists nothing, and `--state disconnected` would leave the connected copy out of the comparison, so the newest disconnected copy would be kept.

Name lookups ask for disabled items too (`include_disabled`), since `enable` takes a disabled item by name.

## Names and IDs

Keys, policies, DNS zones, hostnames and trust requirements are given as arguments by name: the description of a key, policy or trust requirement, the name of a zone, or the full name of a hostname (`db.internal`). Names are looked up with one list call, and each must match exactly one item, ignoring case. No match exits 5, and several exit 2 with the candidates. `--id` gives IDs instead and makes no lookup, and so does a list read from stdin, which carries each item's ID. Options that point at another item come in pairs, one for its name and one for its ID (`--key`/`--key-id`). Systems take IDs only: hostnames are not unique. A system ID is read in upper case, the form the API makes it in and stores (portal `Enclave.Configuration/HashIdProvider.cs`, with the sdk repository's `Enclave.Sdk.Security.Abstractions/SecurityConstants.cs`), so every request and every duplicate check sees one form: the API upper-cases the ID its system routes are given (`SingleSystemQueryHandler.cs`, `BulkSystemUpdateHandler.cs`), and compares a policy gateway's system ID exactly (`PolicyGatewayValidator.cs`), so `--gateway gw001:10.0.0.0/16` sends `GW001`, and `system disable ABCDE abcde` names one system. Tags are given by name only. `org remove-user` takes an email address in place of the account ID, looked up the same way. A partner customer is given by its name, looked up in the partner's customer list, or by `--org-id`. `partner customer remove-admin` takes the admin's email address (`--user`), looked up in the customer's admins, or `--user-id`. `partner customer cancel-invite` takes the invited email address, looked up in the customer's invites. `partner customer add-admin` takes `--user-id` only: the account is a partner user, and listing partner users needs a scope personal access tokens cannot carry (see "Partner API"). The partner portal shows the account ID.

## ID checks

The CLI checks every ID before any call: one malformed ID exits 2 with an error that names it, and no request is sent. `Enclave.Sdk.Api` also escapes IDs in URL paths, so `system decline ../systems/ABCDE` cannot reach another route.

| ID | Format |
|---|---|
| system | letters and digits, read in upper case (see "Names and IDs") |
| tag | `^([a-z0-9]+[-.])*[a-z0-9]+$`, the API's tag rule (portal `TagValidationExtensions.cs`); tags are given by name only |
| organisation (a partner's customers included), account, partner | GUID other than all zeros (`00000000-0000-0000-0000-000000000000`), which names nothing; also in `ENCLAVE_CLI_ORG_ID`, `ENCLAVE_CLI_PARTNER_ID` and a saved default |
| key, policy, zone, hostname, trust requirement | integer, after `--id` or an option naming the item (portal `Enclave.Configuration.Data/Identifiers`, `IdBackingType.Int`). A name goes to the lookup and never into a URL path. |
| partner API invite | found by email in the customer's invites, so the CLI never takes an invite ID from the user |

## Changes run when given

No command asks for confirmation; `--dry-run` shows the request before it is sent. The trade-off is that a mistaken `revoke` or `delete` runs. A revoke cannot be undone: the API marks the system revoked, has no route that restores it, and removes it from the policies that use it as a gateway and from the DNS hostnames that name it (portal `MultipleSystemDeletionHandler.cs`, `SystemRepository.RevokeSystemAndGetAsync`).

A token created in the portal cannot be limited. The portal asks for no scopes (portal-spa `createAccessTokenSaga.ts`), so the API gives the token its default scopes: every organisation scope but `write:billing`, which no command uses (portal `AccountController.CreateAccessToken`). Each scope's policy needs only membership of the organisation, as an owner or an admin (portal `Enclave.Api/WebStartup.cs`, `OrganisationRoleRequirement.cs`), so such a token can run every command that acts in an organisation its account belongs to. A token that carries fewer scopes gets exit 4 `forbidden` where it lacks one. Approving a waiting system needs only the `CanWriteSystems` policy, the same as editing its description (portal `UnapprovedSystemsController.cs`), so a token that can edit systems can also admit them. Showing an organisation and listing its users and invites need the `CanReadOrg` policy, which takes the `ReadOrg` scope. Updating it, removing users, and sending and cancelling invites need `CanWriteOrg`, which takes `WriteOrg` (portal `OrganisationController.cs`, `Enclave.Api/WebStartup.cs`), so a token limited to read scopes cannot change an organisation or who is in it.

## Dry run

`--dry-run` prints the requests `Enclave.Sdk.Api` builds for the change and sends none of them. The Authorization header is left out. The trace names the organisation, or the partner for a partner customer command.

```
{ "dryRun": true, "requests": [ { "method": "PUT", "url": "https://api.enclave.io/org/…/systems/disable", "body": { … } } ], "trace": { … } }
```

- `requests` is a list: a bulk command over 200 IDs shows each call, and an empty `-` list shows none.
- The reads a change depends on still run: name lookups, the read that keeps tags, labels and conditions, and the read `tag set` makes to choose between update and create. Only the change is withheld.
- A request without a body shows `"body": null`.
- Partner customer commands take `--dry-run` like any other command that changes something.
- `login`, `logout` and `org use` change only local files and do not take `--dry-run`.

The CLI captures the requests through `EnclaveClientOptions.HttpMessageHandler` (`Enclave.Sdk.Api`). Printing the captured request keeps URL building in one place and shows exactly what would be sent. The CLI answers each captured change itself, with status 200 and the body `{}`, which every `Enclave.Sdk.Api` call accepts, so the command goes on to its next call; nothing read from that answer is printed.

## Create and update

- Every field is set with a flag. An update sends only the fields given; the rest are left as they are.
- A create sends a value for every setting that changes behaviour. When a flag is left out, it sends the value this document gives, for example enabled unless `--disabled`, so a change to the API's own defaults does not change what a command does. `--dry-run` shows every value sent.
- `--set-tags` and `--set-systems` replace the whole list, and `--set-tags ""` clears it. Tags decide policy membership, so the flag's name says it replaces.
- `--add-tags` and `--remove-tags` change the list in place: the CLI reads the item, then patches the whole list. A change someone else makes between the read and the patch is overwritten; `--set-tags` gives an exact list.

## Details

- Options that contradict each other exit 2:
  - `--for` with `--until`, or `--then` without either;
  - `--auto-approve` with `--require-approval`;
  - `--industry-discount` with `--no-industry-discount`, and `--hard-limit` with `--no-hard-limit`;
  - `--enable-gateway-for` with `--disable-gateway`;
  - a name with its ID option: `--org` with `--org-id`, `--user` with `--user-id`, a name argument with `--id`, or `ENCLAVE_CLI_ORG` with `ENCLAVE_CLI_ORG_ID`.
- An option a command does not take, such as `--dry-run` on a read or `--partner-id` on an organisation command, is unknown to it and exits 2.
- `--pending` with options only enrolled systems have (`--state`, `--os`, `--type`, `--gateway`, `--include-disabled`, `--not-seen-for`, `--duplicates`, the gateway flags) exits 2, and so does `--waiting-for` without `--pending`. With `--pending`, `--sort` takes the waiting-systems sort values. The waiting-systems search also takes `os:` and `type:` terms, but `--os` and `--type` stay on enrolled systems by design; `--filter "os:Windows"` reaches those terms with `--pending`.
- An update with no change flag exits 2, `tag set` included.
- A flag or argument given `""` or only white space sets the empty value only where an empty value means something: it clears an optional field, setting or list (`--set-active-hours ""`, `--set-tags ""`, `trust update --set-audience ""`). Where an empty value means nothing (a name, an email address, an ID, a filter, a required setting), the command exits 2 `invalid_argument` with the other argument checks, before the token is read and before any call. The CLI never treats such a value as a flag left out: an empty value usually comes from an unset shell variable, and leaving the flag out would widen the command, so `system list --tag "$RETIRED" | system revoke -` would revoke every system.
- An empty or blank name, email address, domain or contact name names nothing, so it exits 2 the same way: `--org`, `org use <name>`, the email address of `org invite`, `org cancel-invite` and `org remove-user`, a partner customer's name and `partner customer update --name`, `--user` and `--email` on the partner customer commands, and `--owner`, `--domain` and `--contact` on `partner customer create`, which sends null for a flag left out. So does the description or name a `key`, `policy`, `trust` or `dns` command takes, whether it names the item to create or one to look up, a blank one among several included (`key delete "build agents" ""`), and `dns update-hostname --name`: the API refuses a blank description or name for each of these items (portal `EnrolmentKeyCreateValidator.cs`, `PolicyCreateModelValidator.cs`, `TrustRequirementCreateModelValidator.cs`, `DnsZoneCreateValidator.cs`, `DnsRecordCreateValidator.cs`, and the patch validators), so none has one. An update option given a blank value the API refuses exits 2 the same way: `--description` on `key update`, `policy update` and `trust update` (`EnrolmentKeyPatchModelValidator.cs`, `PolicyPatchModelValidator.cs`, `TrustRequirementPatchBasicValidator.cs`), `dns update-zone --name` (`DnsZonePatchValidator.cs`), `tag set --colour`, a hex code or none (`TagPatchModelValidator.cs`), and `tag set --name`, a tag name. So does `org update --name`: the API refuses an empty name and stores one of white space (`OrganisationPatchModelValidator.cs` checks only its length), which names nothing. Optional text the API takes empty is cleared by `""`: `--notes` on every command that takes it, `system update --description` (with `--pending` too), `org update --website` and `--phone`, and `partner customer update --contact`.
- A list filter given `""`, only white space, or a list with no entries (`--tag ,`) filters by nothing, so it exits 2 the same way, keyed by the option: `--filter` on `system list`, `key list`, `policy list`, `tag list`, `trust list`, `dns list-hostnames` and `log`; `--tag` on `system list`, `key list` and `policy list`; `--key` on `system list`; `--zone` on `dns list-hostnames`; and `--user` and `--level` on `log`. The other filter flags take a value from a fixed set, a number, an ID, a duration or a time, and `""` is not one of those.
- `--add-tags` and `--remove-tags` given `""`, only white space or a list with no entries add or remove nothing, so they exit 2 the same way, keyed by the option, on `system update` (with `--pending` too), `key update` and `dns update-hostname`. On a create, a list flag given no entries exits 2 the same way, since the create sends an empty list for a flag left out, so the value sets nothing: `key create --tags`, `policy create --senders`, `--receivers`, `--trust` and `--trust-id`, `dns create-zone --auto-dns-tags`, and `dns create-hostname --tags` and `--systems`. So does a value that is blank before its label, which names no range, country or subnet, on `key create --allow-ip`, `policy create --subnet-filter`, the `--allow-` and `--block-` flags of `trust create`, and `system update --enable-gateway-for`. On a create, `--acl ""`, `--gateway ""` and `--claim ""` exit 2 as values not in their form. `tag set --trust ""` and `--trust-id ""` replace the tag's trust requirements with none, as a `--set-` flag clears its list. A comma list with an empty entry (`--tag "web,"`, `--set-tags "web,,db"`, `--trust "uk only,"`, `--id "1,,2"`, `,`, or `--id 5 --id ""`) exits 2 the same way, on every comma-list option and `--id`, and so does a `--gateway` or `--set-gateway` value with an empty route: dropped, the entry would shorten the list, and an empty entry usually comes from an unset shell variable. `""` or only white space alone keeps its own meaning. A repeated `--set-` flag (`--set-allow-ip`, `--set-acl`, `--set-subnet-filter`, the `--set-allow-` and `--set-block-` flags of `trust update`, `--set-gateway`, `--set-claim`) given `""` or only white space alone clears its list, sending an empty list with no read where the read would only keep labels (`key update --set-allow-ip ""` sends `[]`), and a blank value among others, or a label with nothing before it (`--set-allow-ip 10.0.0.0/8 --set-allow-ip ""`, `--set-allow-ip =office`), exits 2 the same way, on `key update`, `policy update` and `trust update`.
- Any `--set-` list flag given `""` clears the list (`--set-tags ""`, `--set-trust ""`, `--set-systems ""`, `--set-auto-dns-tags ""`).
- An empty label (`range=`) is sent as a null `description` or `name`.
- A context source lower in the precedence is not read when a higher one is given, so a malformed lower source does not fail the command. A saved default that is read and is not in the form `org use` saves exits 2, naming the file.
- `--until` in the past exits 2. The CLI sends the expiry as a UTC instant.
- A duration that reaches beyond the times the CLI holds, years 1 to 9999, exits 2 naming its option: `--for 5000000d`, `--since 1000000d`, `--not-seen-for 1000000d`.
- Integer IDs are 32-bit, and a larger number exits 2. Stdin with no bytes after `-` is not a list and exits 2.
- ACL ports are a port from 1 to 65535 or a range `low-high` with low no greater than high; anything else exits 2.
- `--active-hours` takes `<days> <start>-<end> [<zone>]`. Days are `mon` to `sun`, a range (`mon-fri`, `sat-sun`) or a comma list (`mon,wed,fri`); times are 24-hour `HH:MM`. Anything else exits 2.
- A hostname's zone is the longest zone name it ends in, at a label boundary: with zones `internal` and `eu.internal`, `db.eu.internal` is in `eu.internal`. The record name is the rest and may contain dots. A name with no dot, which is not a full hostname, or one equal to a zone's name, exits 2. A full hostname whose zone does not exist exits 5 `not_found`. `dns update-hostname --name` takes a full hostname in the same zone; another zone exits 2, since the API cannot move a record between zones.
- `log` asks for pages of 200, or of `--limit` when that is smaller and none of `--user`, `--level`, `--filter` or `--until` is given; with neither `--limit` nor `--since` the limit is 100, which without those 4 is one page of 100. Those 4 leave entries out, so nothing bounds how many entries the CLI reads before `--limit` of them match, and pages of a small limit would take a call per entry read. `--until` leaves out newer entries before `--limit` counts. With `--since` and `--limit`, reading stops at whichever comes first. `--user` matches the whole `userName`, ignoring case; `--filter` matches part of the message, ignoring case. `--since` and `--until` given a duration count back from now. The API pages by skipping entries, so an entry written while the CLI reads moves older entries onto later pages, and a page can begin with entries already read. The API also stores entries in batches every 2 seconds, each with the time of its own event (portal `Enclave.ActivityLog/ActivityLogSink.cs`), so an entry stored late can land among entries already read. The CLI prints each entry once: it drops an entry on a later page that it has read already, and prints every other entry, newest first, so an entry stored late takes its place by time. Entries have no ID (portal `LogEntryModel.cs`), so 2 distinct entries alike in every field and in time that fall on different pages print once.
- `key update --keep-disconnected` on a general-purpose key is passed to the API, which refuses it (portal `EnrolmentKeyModifyHandler.cs`).
- `commands` takes a command's words, `commands partner customer create` included, and prints `{ "commands": [ { "command", "description", "arguments": [ { "name" } ], "options": [ { "name", "values" } ] } ], "errors": [ { "code", "exitCode" } ] }`.
- `commands <list command> --search-keys`, for `system list` (with or without `--pending`), `key list`, `policy list` and `tag list`, adds the search keys that list's `--filter` accepts, as the API gives them (`GetSearchKeysAsync`, `GET /org/{orgId}/<list>/meta/search-keys`). It makes that one call, so it needs a token and an organisation. Without `--search-keys`, `commands` needs neither and makes no call.
  - The keys go on that command's entry as `searchKeys`, a list of `Enclave.Sdk.Api`'s `SearchKey` models unchanged: `{ "command": "key list", "description", "arguments", "options", "searchKeys": [ { "name", "modifiers", "dataType", "description", "hintText", "hintValues", "canHaveMultiple", "isDefault", "useExactMatch" } ] }`. `errors` is printed as without `--search-keys`.
  - `commands system list --pending --search-keys` gives the keys of the systems waiting for approval (`GET /org/{orgId}/unapproved-systems/meta/search-keys`); the entry is `system list`'s.
  - `--search-keys` takes `--org` and `--org-id`, and the organisation is chosen as for any other command (see "Context").
  - `--search-keys` with no command words, with a noun, or with any command but those 4 lists exits 2 `invalid_argument`. So do `--pending` without `--search-keys` or with a list other than `system list`, and `--org` or `--org-id` without `--search-keys`. These are argument errors, so they exit 2 with or without a token or organisation, and make no call.

## Output

- JSON, using the `Enclave.Sdk.Api` models unchanged, with `trace` added at the end. There's one output format, which serves both the calling program and the person reading the call.
- JSON on stdout and stderr is indented, so the person reading the call can follow it.
- `trace` shows how the command ran: which API and organisation it used, and what it sent. It comes last in every document a command prints, on success and on failure:
  - `tokenSource`: where the token came from: `ENCLAVE_CLI_PAT`, the path of `credentials.json`, or `prompt` for `login`.
  - `api`, and `partnerApi` for `partner` commands: the addresses the command called.
  - `orgId`: the organisation the command acted in. `status` shows what chose it.
  - `partnerId`, for `partner` commands.
  - `requests`: each request sent, in order, as `"<METHOD> <URL>"`. Under `--dry-run` the changes aren't sent, so only the dry run's `requests` lists them.
  - `saved`: the file `login` or `org use` wrote.
  - `cause`: on failure, the .NET exception behind an error the API sent no problem details for, such as a network failure or a timeout.

  A part is left out when its step didn't happen, and `trace` is left out when nothing happened, as for a parse error or `commands`. `trace` never holds the token or the Authorization header. A command reading a list from `-` reads only `kind` and `items`, so `trace` doesn't affect it.
- Lists: `{ "kind": "system", "items": [...], "total": <n>, "trace": { … } }`. `total` is the number of items printed, `log` included. `kind` names what the items are (`system`, `pending-system`, `key`, `policy`, `tag`, `zone`, `hostname`, `trust`, `log`, `org` for `org list` and `login`, `user` for `org list-users`, `invite` for `org list-invites` and `partner customer list-invites`, `customer`, `admin`), so a command reading the list from stdin can check it.
- A list is printed once every page has been read. If a page read fails, the command exits with that error and prints nothing, so stdout never holds part of a list.
- Redirected stdout and stderr are UTF-8 without a byte order mark (RFC 8259 section 8.1), on every OS. stdin is read as UTF-8, or in the encoding a byte order mark at its start names, so a list one run prints reads back in the next. Windows PowerShell 5.1 shows non-ASCII characters in captured output correctly only after `[Console]::OutputEncoding = [Text.Encoding]::UTF8`.
- Enrolment key output includes the key's secret, `key` (`EnrolmentKeyModel.Key`).
- `commands system list` describes one command, its options and their allowed values.
- Common questions have a filter, so a script needs `jq` only to pull out a single field, such as a new key's secret.

## Errors and exit codes

stderr carries only the error, one JSON object: `{ "error": { "code", "status", "title", "detail", "errors" }, "trace": { … } }`, with `trace` as "Output" describes it. A command that succeeds writes nothing to stderr, except `login`'s questions (see "Login, logout and status"). `code` comes from a fixed set the CLI owns, listed by `commands`. `status`, `title`, `detail` and `errors` carry the API's problem details when the API sent them.

| Exit | `code` | Meaning |
|---|---|---|
| 0 | | success |
| 1 | `api_error`, `not_implemented` | any other API error; a command the CLI lists that has no handler, which makes no call |
| 2 | `invalid_argument`, `no_org`, `no_partner` | bad arguments, bad ID, a name that matches several items, no organisation or partner chosen |
| 3 | `token_missing`, `token_invalid` | no token, a token with a character no token holds, or HTTP 401 |
| 4 | `forbidden` | HTTP 403: the token lacks the scope |
| 5 | `not_found` | an item the command was given does not exist: HTTP 404 on a single-ID command, the API's answer that an item an option names does not exist, a name that matches nothing, or an organisation the token does not see |
| 6 | `transient` | network failure, timeout, HTTP 429 or 5xx: retrying can succeed |

Parse errors (unknown option, missing argument) follow the same rules: JSON on stderr, nothing on stdout, exit 2, with any suggestion in `detail`. System.CommandLine's default writes plain text and help and exits 1, so the CLI replaces its parse-error action. A command line with several problems gives one error object: `detail` names the first, and `errors` lists them all in the API's shape, an object keyed by the option or argument name with a list of messages each (`{ "--bogus": [ "…" ] }`), so `errors` has one shape whether it came from the API or the CLI. `errors` is empty when its only message is the one in `detail`. An unknown command is the only problem reported for its command line, since the options after it belong to a command the CLI can't identify. An error never repeats any part of the value given to an unknown option, however it is joined to the option, or anything glued to the option's name, since that value could be a token passed by mistake. An unknown option is named only in the form the CLI's options take: `--` and lower-case words joined by hyphens, up to a `=`, `:` or space (`--token=…`, `--token:…` and `"--token …"` are named `--token`), or `-` and one letter or digit (`-t…` is named `-t`). An option written any other way, such as one with a capital in its name or a token glued to it, is reported without its name, under the key `options`. A word after an unknown option that carries no value of its own is taken as its value and left out; after one that carries a value, the word is reported as an argument the command does not take.

- A name that matches nothing exits 5 `not_found`, so a caller can tell an item that does not exist from a command written wrongly. A name that matches several items exits 2 `invalid_argument`, and the error carries `candidates`, the items that matched. `no_org` is for an organisation that was not chosen at all, and also carries `candidates`, the token's organisations as `{ id, name }`.
- An API 404 exits 5 `not_found` when it is about the item the command names. The API's answers that an item an option names does not exist exit 5 too: the problem types `no-such-system` (404, a `--systems` or `--set-systems` system; portal `DnsRecordHandlerBase.cs`), `no-such-zone` (404, portal `DnsRecordCreateHandler.cs`) and `trust-requirement-does-not-exist` (422, a `--trust-id` or `--trust` requirement; portal `TrustRequirementExceptionExtensions.cs`). Any other 404 about another item exits 1 `api_error` and carries the API's detail, so `dns update-hostname` exits 5 for the problem type `dns-record-not-found` (portal `DnsController.cs`) and `no-such-system`, and 1 for any other 404. A policy gateway the API refuses exits 1, since its answer does not say whether the system or its routes are wrong (portal `PolicyGatewayValidator.cs`).
- Checks run in this order: arguments (exit 2), the token (3), the organisation or partner (2, or 5 for an organisation name that matches nothing), then the call. A command with bad arguments fails the same way with or without a token.
- `--help` and `--version` are the only output that isn't JSON. `enclave-cli` with no arguments prints the help and exits 0.

`Enclave.Sdk.Api` throws `EnclaveApiException` only for `application/problem+json` responses (`Handlers/ProblemDetailsHttpMessageHandler.cs`), and throws `HttpRequestException` with the status for any other failure. The CLI maps those status codes to the same exit codes, so a plain 401 or a proxy's 502 gets 3 or 6 as well.

## Login, logout and status

- `login` sets up the CLI for a person at a terminal: it asks for a personal access token, checks it, then asks for a default organisation. Programs don't run it; they set `ENCLAVE_CLI_PAT`.
- It asks only when stdin and stderr are both terminals, and the questions go to stderr, so stdout holds only the JSON. Otherwise it exits 3 `token_missing`, with an error that says to run `login` in a terminal such as Windows Terminal, cmd or PowerShell, or to set `ENCLAVE_CLI_PAT`. Git Bash's own window (mintty) gives .NET pipes, not a terminal, so `login` can't ask there.
- The token question names the API host and shows `*` for each character typed or pasted: `Personal access token for api.enclave.io:`. When `credentials.json` already holds a token saved for that API address, the question ends `[saved]`, and Enter keeps it. Any other empty answer exits 3 `token_missing`.
- `login` checks the token with one call (`GetOrganisationsAsync`, which needs the `ReadOrgList` scope). A token the API refuses exits 3 `token_invalid`, and nothing is saved.
- It then shows the token's organisations in a picker (Spectre.Console's selection prompt) that scrolls and takes type-to-search, since a partner's staff can see hundreds. The saved default comes first when the token sees it, and `No default` comes last. With `No default`, a command given no organisation exits 2 `no_org` when the token sees several, so it can't act on a customer by mistake. A token that sees no organisation gets no picker.
- `login` then writes `credentials.json`, with the choice as `defaultOrgID` (`No default` leaves it out), and prints the token's organisations as an `org` list.
- `credentials.json` holds `personalAccessToken`, `apiBaseUrl`, `partnerApiBaseUrl` where the partner API is not production's, and `defaultOrgID`. `login` writes the addresses of the environment it logged in to (see "Environments"). On Linux and macOS it creates `~/.enclave` as 0700 and the file as 0600. `Enclave.Sdk.Api` reads the token from this file too, and the address from `baseUrl` (`EnclaveClient.ReadCredentialsFile`), so another tool built on it uses production's address.
- The CLI reads `credentials.json` itself and passes `EnclaveClientOptions` to `Enclave.Sdk.Api`. Tests can then point it at a temporary directory, and supply each environment's addresses through the host, so a run with `ENCLAVE_CLI_PAT` reaches the test server.
- When the user profile path is empty or not fully qualified, as in a container whose `HOME` is relative, there is no home directory: the CLI doesn't read `credentials.json`, the environment variables still work, and `login`, `logout` and `org use` exit 2 `invalid_argument` and write nothing.
- `logout` deletes `credentials.json`, the default organisation with it, and prints `{ "path": "…", "deleted": true|false }`; `deleted` is false when there was no file. The token stays valid until it is revoked in the portal. Other tools built on `Enclave.Sdk.Api` read the same file and lose the token too.
- `status` makes one `GetOrganisationsAsync` call and prints `{ "org": { "id", "name", "role", "source" }, "partner": { "id", "source" } }`, and its trace gives `tokenSource`. A source is the option or variable that chose it (`--org-id`, `ENCLAVE_CLI_ORG`, …), the path of the file it came from, or `only-organisation` when the token sees one organisation. `org` is null when none is chosen and the token sees several; `partner` is null when none is chosen. An organisation the token does not see exits 5 `not_found`, whether given by name or ID, so `status` succeeds only when the token can act in the organisation. `status` takes `--org`, `--org-id` and `--partner-id`, to show what a command given them would use.
- `org use` saves the organisation's ID as `defaultOrgID` in `credentials.json`, leaving the rest of the file as it is, and prints the organisation's model. It makes one lookup call, and an organisation the token does not see exits 5 `not_found`.
- No command prints the token, including under `--dry-run`. A test runs every command that changes something with a known token and checks the token appears on neither stdout nor stderr.

## Environments

The CLI works against production unless told otherwise. Staging is for Enclave's own staff, so `login --staging` and `ENCLAVE_CLI_ENV` are hidden: no help, `commands` output, README or `docs/commands` page names them or staging, and no error names them unless the command line or environment gave them.

| Environment | API | Partner API |
|---|---|---|
| production | `https://api.enclave.io` | `https://partner-api.enclave.io` |
| staging | `https://staging-api.enclave.io` | `https://staging-partner-api.enclave.io` |

- `login` saves production's API address in `credentials.json` beside the token, and `login --staging` saves both of staging's addresses. Later commands send the token to them. The environment's name isn't saved.
- `ENCLAVE_CLI_ENV` takes `production` or `staging`, ignoring case, and applies only to `ENCLAVE_CLI_PAT`. Any other value exits 2 `invalid_argument`, with an error that doesn't list the values.
- `credentials.json` holds one token, so `login --staging` replaces a production login, and the other way round. To work in both, keep one login and use `ENCLAVE_CLI_PAT` and `ENCLAVE_CLI_ENV` for the other.
- The `api` and `partnerApi` parts of `trace` show which environment a command reached.

## Calls per command

One `Enclave.Sdk.Api` call per command, with these exceptions:

- A list makes one call per page of 200, the most the API returns per page (portal `PaginationDefaults.cs`), until the response's `metadata.nextPage` is null. `log` reads only the pages it needs.
- A bulk command makes one call per 200 IDs.
- Looking up an organisation by name, or with no organisation chosen, adds one call. `commands` makes no call, except with `--search-keys`, which makes one, plus that lookup when the organisation needs it.
- A key, policy, zone or trust requirement given by name adds one call, and so does a customer given by name, or an admin or invite given by email.
- `--add-tags` and `--remove-tags` read the item first, which adds one call. So do `--set-subnet-filter`, `--set-allow-ip`, `--set-acl`, `--enable-gateway-for` and the `trust update` `--set-` flags, to keep existing labels and, on trust requirements, the conditions of other kinds.
- `tag set` on a tag that does not exist makes a second call to create it.
- `dns create-hostname` reads the zone list to find the hostname's zone, and so does `dns update-hostname --name`, which also reads the hostname first when it is given by `--id`.

## Partner API

The partner API is a separate service (portal `src/Enclave.Partner.Api`) with every route under `/partner/{partnerId}/`. It covers the partner (properties, users, invites) and its customers (properties, admins, invites, auto-sync). The CLI uses the customer routes only, the ones a personal access token can reach.

- It runs on its own host, beside the main API's (see "Environments"). `Enclave.Sdk.Api`'s `EnclaveClientOptions.PartnerApiBaseUrl` defaults to production, as `BaseUrl` does.
- Personal access tokens can carry the partner scopes `ReadCustomers` and `WriteCustomers`, and no other partner scope (portal `Enclave.Accounts/Config/EnclaveIdentityClientConfig.cs`). The partner API requires the scope claim on the token (portal `Enclave.Api.Scaffolding/Authorisation/AuthorizationExtensions.cs`). With a personal access token:
  - The customer routes work: reading needs `ReadCustomers`, and changes and the invite list need `WriteCustomers` (portal `CustomersController.cs`).
  - The partner's own properties, users and invites need `ReadPartnerList`, `ReadPartnerInfo` or `WritePartnerSettings` (portal `Enclave.Partner.Api/WebStartup.cs`), which a personal access token cannot carry, so the CLI has no commands for them.
  - The partner ID cannot be looked up, so `--partner-id` and `ENCLAVE_CLI_PARTNER_ID` take an ID. The partner portal shows it.
- A customer is an organisation, and the partner API identifies it by its organisation ID (portal `CustomersController.cs` parses the route's customer ID as an `OrganisationGuid`). Partner staff work on a customer's systems, policies and the rest through the main API, where `org list` includes the customer's organisation with `PartnerAccess` set:

  ```
  enclave-cli partner customer list
  enclave-cli system list --org-id <orgId>
  ```

- `org cancel-invite` and `partner customer cancel-invite` both take an email address. The main API cancels an invite by email (`CancelInviteAync(email)`); the partner API cancels by invite ID, so the CLI looks the email up in the customer's invites (`CustomerAdminInviteModel` carries both).

## Left out

- Enrolling a system (`IAuthorityClient.EnrolAsync`): the agent `enclave` does that.
- Account settings (password, 2FA) and accepting organisation or partner invites: these are browser sign-in flows.
- Payment, and the partner API's Gradient billing endpoints.
- The partner API's `countries` and `referlink` (data for the partner portal's screens) and `customer oldest-version`.
- The partner's own properties, users and invites, and listing partners: personal access tokens cannot carry the scopes they need (see "Partner API").
- Listing systems by DNS name. The API binds a `dns` parameter on the systems list (portal `Enclave.Api/Modules/SystemManagement/Systems/Models/SystemsRequestModel.cs`), and its handler never reads it (`Systems/Handlers/PaginatedSystemsHandler.cs`), so the list it returns holds every system. `dns show-hostname <name>` shows what a hostname answers to: the systems it names (`systems`) and the tags whose systems it answers for (`tags`) (portal `Dns/Handlers/SingleDnsRecordQueryHandler.cs`).

## Known limitations

Known, and left as they are. The CLI passes the API's answers on as they come.

- A partner command given an `--org-id` the partner does not have exits 0 with empty lists, or 6, not 5: the partner API answers it with 200 and empty lists, or 500. `remove-admin --user` and `cancel-invite --email` then exit 5, since the address matches nothing in the empty list.
- `partner customer update --contact ""` saves an empty contact.
- `key create --tags a,a` sends `a` twice, and the API keeps both.
- An error marked `application/problem+json` whose body is not valid JSON exits 1, whatever its status: `Enclave.Sdk.Api` fails to read it before the CLI sees the status.
- A TLS failure exits 6 `transient`, like a network failure, though retrying does not fix it.
- `ENCLAVE_CLI_ORG` set to only spaces makes a lookup, then exits 2.
- `--notes ""` on a create sends an empty note.
- `key enable --for` reads a one-key list from `-`; `system enable --for` refuses `-`.
- What Ctrl+C prints and exits with is not specified.
- `not_implemented` stays in the error codes, though every command has a handler, so none gives it.
- CI runs the tests on Linux only.
- Release binaries are not signed or notarised.

## `Enclave.Sdk.Api` changes

These were added to `Enclave.Sdk.Api`, with tests there, for the CLI. The API itself did not change for numbers 1 to 10. `Enclave.Sdk.Api.Data` is built from the portal repository, so a model it lacks or has wrong is defined or corrected in `Enclave.Sdk.Api`.

1. IDs are escaped in URL paths, and an empty ID, `.` or `..` throws.
2. `EnclaveClientOptions.HttpMessageHandler` sends every request through a caller's handler, which `--dry-run` uses to capture the requests.
3. `PatchClient.Set` takes `null`, so an update flag given an empty value (`--set-active-hours ""`) clears the field.
4. Enrolment key delete, single and bulk, for `key delete`.
5. `CreateOrganisationClient(OrganisationGuid)` returns `IOrganisationScopedClient`, with `OrgId` and every call but no `Organisation`, and makes no organisation lookup. The CLI builds its organisation client this way from `--org-id`, `ENCLAVE_CLI_ORG_ID` and the saved default; `OrganisationGuid.TryParse` reads an ID.
6. A failed response that is not problem+json throws `HttpRequestException` with its status, on every call, including `RemoveUserAsync`, `InviteUserAsync` and `CancelInviteAync`, which reported such failures as success.
7. `GetSearchKeysAsync` on the systems, unapproved systems, enrolment keys, policies and tags clients, so `commands` can describe the keys `--filter` accepts.
8. `CreatePartnerClient(PartnerId)`, whose `Customers` client covers the customer routes. `EnclaveClientOptions.PartnerApiBaseUrl` defaults to `https://partner-api.enclave.io`.
9. `GatewayPriorityType.Prioritised` is sent and read as `Ordered`, the API's name for it. `Enclave.Sdk.Api.Data` names it `Prioritised` (portal `Enclave.Sdk.Api.Data/Duplicated/GatewayPriorityType.cs`), and the API uses the sdk repository's enum (`Enclave.Sdk.Network/NetworkPolicy/GatewayPriorityType.cs`). `GatewayPriorityTypeJsonConverter` does the mapping, and the CLI adds it to the options it prints models with.
10. `RemoveUserAsync`, `InviteUserAsync` and `CancelInviteAync` return the model the API answers with (portal `OrganisationController.cs`), so `org remove-user`, `org invite` and `org cancel-invite` print it. A successful response with no model throws `InvalidOperationException`.
11. The sort modes the API added in portal PR #648: `LastConnected`, `State` and `Version` for the systems list, and `DescriptionOrHostname` for the waiting-systems list.

## Examples

```sh
# 1. Log in, then change the default organisation
enclave-cli login
enclave-cli org use Acme
enclave-cli org use --id 3f2a9c1e-7b4d-4e8a-9c61-2d5b8e0f4a17

# 2. In CI, list the connected Linux build servers in one organisation without touching the shared default
ENCLAVE_CLI_PAT="$CI_ENCLAVE_PAT" ENCLAVE_CLI_ORG=Acme enclave-cli system list --tag build --os linux --state connected
ENCLAVE_CLI_PAT="$CI_ENCLAVE_PAT" ENCLAVE_CLI_ORG_ID=3f2a9c1e-7b4d-4e8a-9c61-2d5b8e0f4a17 enclave-cli system list --tag build --os linux --state connected

# 3. Approve every system waiting that enrolled with key 12
enclave-cli system list --pending --key-id 12 | enclave-cli system approve -

# 4. Show a reviewer what that approval would send, without sending it
enclave-cli system list --pending --key-id 12 | enclave-cli system approve - --dry-run

# 5. Decline systems that have been waiting for approval for more than a week
enclave-cli system list --pending --waiting-for 7d | enclave-cli system decline -

# 6. Give contractors access for 8 hours through their policy
enclave-cli policy enable contractors --for 8h
enclave-cli policy enable --id 23 --for 8h

# 7. Let a visitor's laptop in for a day, then revoke it automatically
enclave-cli system enable K7P2Q --for 24h --then revoke

# 8. Make a key for CI runners, usable only from the CI network, that removes each runner's system 10 minutes after it disconnects, and keep its secret
ENROLMENT_KEY=$(enclave-cli key create "ci runners" --ephemeral --tags ci,runner --allow-ip 198.51.100.0/24 --keep-disconnected 10m | jq -r .key)

# 9. Rotate an enrolment key: create the replacement, then disable the old key
enclave-cli key create "build agents 2026-10" --tags build,linux && enclave-cli key disable "build agents 2026-04"
enclave-cli key create "build agents 2026-10" --tags build,linux && enclave-cli key disable --id 12

# 10. Add a tag to a system and keep the tags it has
enclave-cli system update ABCDE --add-tags monitoring

# 11. Let the API servers use the database policy too, checking the request first
enclave-cli policy update "web to db" --set-senders web,api --dry-run
enclave-cli policy update "web to db" --set-senders web,api
enclave-cli policy update --id 42 --set-senders web,api

# 12. Let a contractor's laptop in until 17:30 on Friday, then switch it off again
enclave-cli system enable M4R8T --until 2026-10-09T17:30

# 13. Delete every disabled enrolment key
enclave-cli key list --state disabled | enclave-cli key delete -

# 14. Revoke systems that have not connected for 90 days
enclave-cli system list --not-seen-for 90d | enclave-cli system revoke -

# 15. Point db.internal at the 2 database systems
enclave-cli dns create-hostname db.internal --systems ABCDE,FGHIJ --notes "primary database pair"

# 16. Remove every hostname for old-api, after checking which ones match
enclave-cli dns list-hostnames --filter old-api
enclave-cli dns list-hostnames --filter old-api | enclave-cli dns delete-hostname -

# 17. See every option system list takes, and the values each accepts
enclave-cli commands system list

# 18. Make a change in the Acme organisation, whatever the saved default is
enclave-cli policy disable "web to db" --org Acme
enclave-cli policy disable --id 42 --org-id 3f2a9c1e-7b4d-4e8a-9c61-2d5b8e0f4a17

# 19. Offboard a person: remove their account and cancel any invite still pending
enclave-cli org remove-user sam@example.com
enclave-cli org cancel-invite sam@example.com

# 20. See how many systems each customer has enrolled (each customer's enrolledSystems)
enclave-cli partner customer list

# 21. Let web servers reach the databases on PostgreSQL, checking the request first
enclave-cli policy create "web to db" --senders web --receivers db --acl tcp:5432 --dry-run
enclave-cli policy create "web to db" --senders web --receivers db --acl tcp:5432

# 22. Give support SSH access to production until 18:00, then disable the policy
enclave-cli policy create "support ssh" --senders support --receivers prod --acl tcp:22 --until 18:00

# 23. Open DNS and HTTPS from the office laptops to the build farm, only for staff signed in to Entra ID
enclave-cli policy create "office to build farm" --senders office,laptop --receivers build --acl udp:53 --acl tcp:443 --trust "entra staff"
enclave-cli policy create "office to build farm" --senders office,laptop --receivers build --acl udp:53 --acl tcp:443 --trust-id 3

# 24. Replace a policy's rules: build servers may now reach the artifact store on 443 and 8000-8100 only
enclave-cli policy update "build to artifacts" --set-acl tcp:443 --set-acl tcp:8000-8100
enclave-cli policy update --id 57 --set-acl tcp:443 --set-acl tcp:8000-8100

# 25. Make GW001 a gateway for the office LAN, then route staff traffic for it through GW001
enclave-cli system update GW001 --enable-gateway-for "10.0.0.0/16=Office LAN"
enclave-cli policy create "staff to office LAN" --senders staff --gateway GW001:10.0.0.0/16 --subnet-filter 10.0.0.0/16 --acl any

# 26. Require staff to be signed in to Entra ID and in the engineering group
enclave-cli trust create "entra staff" --authority azure --tenant 9b1c3a52-7f0e-4d8a-b0a4-2c6e1d5f8a31 --claim groups=4e2d8c1a-0b7f-4c39-9a65-1f3e7d2b6c84

# 27. Refuse connections from outside the UK and from one known bad range
enclave-cli trust create "uk only" --allow-country GB --block-ip 203.0.113.0/24

# 28. Every system tagged prod must also meet the "uk only" requirement
enclave-cli tag set prod --trust "uk only"
enclave-cli tag set prod --trust-id 5

# 29. Give each system tagged web a name in the internal zone automatically
enclave-cli dns create-zone internal --auto-dns-tags web

# 30. Allow the cleaning crew's tablets in only during office hours
enclave-cli policy create "facilities tablets" --senders tablets --receivers printers --acl tcp:9100 --active-hours "mon-fri 08:00-18:00 Europe/London"

# 31. Disable a policy by its description
enclave-cli policy disable "web to db"
enclave-cli policy disable --id 42

# 32. Stop a key enrolling new systems without approval
enclave-cli key update "build agents" --require-approval
enclave-cli key update --id 12 --require-approval

# 33. Show the last day's activity
enclave-cli log --since 24h

# 34. Remove a customer admin who has left the partner
enclave-cli partner customer remove-admin "Globex Ltd" --user alex@example.com

# 35. Disable several policies by ID in one call
enclave-cli policy disable --id 42,43,57

# 36. Check which token, organisation and partner the CLI will use
enclave-cli status

# 37. Find every gateway and the subnets it serves
enclave-cli system list --gateway

# 38. List systems: connected ones first, then the most recently seen
enclave-cli system list --sort recently-connected

# 39. Find systems running an agent older than 2024.8.0, using the API's search syntax
enclave-cli system list --filter "version:<2024.8.0"

# 40. Find the Windows systems that are offline, and how many (total)
enclave-cli system list --os windows --state disconnected

# 41. Tag a system before approving it, then approve it
enclave-cli system update XYZ12 --pending --set-tags kiosk,lobby && enclave-cli system approve XYZ12

# 42. Take a tag off a system
enclave-cli system update ABCDE --remove-tags legacy

# 43. Stop GW001 acting as a gateway
enclave-cli system update GW001 --disable-gateway

# 44. Disable 3 systems at once
enclave-cli system disable ABCDE FGHIJ KLMNO

# 45. Disable every system listed in a file, one ID per line
enclave-cli system disable $(cat quarantine.txt)

# 46. Show an existing enrolment key with its secret
enclave-cli key show "build agents"
enclave-cli key show --id 12

# 47. List the keys that approve automatically and are tagged ci
enclave-cli key list --approval automatic --tag ci

# 48. Let a key enrol 5 more systems, from the office network only
enclave-cli key update "build agents" --uses 5 --set-allow-ip 203.0.113.0/24
enclave-cli key update --id 12 --uses 5 --set-allow-ip 203.0.113.0/24

# 49. Let a key enrol for 2 weeks, then delete it
enclave-cli key enable "contractor laptops" --for 14d --then delete
enclave-cli key enable --id 31 --for 14d --then delete

# 50. List the disabled policies
enclave-cli policy list --state disabled

# 51. Remove a policy's office-hours restriction
enclave-cli policy update "facilities tablets" --set-active-hours ""
enclave-cli policy update --id 61 --set-active-hours ""

# 52. Allow ping and a UDP port range between the monitoring and app servers
enclave-cli policy create "monitoring" --senders monitoring --receivers app --acl icmp --acl udp:8125-8126

# 53. Route the office LAN through 2 gateways: shared between them, through GW001 with GW002 as standby, or through whichever is closest
enclave-cli policy create "office LAN" --senders staff --gateway GW001:10.0.0.0/16 --gateway GW002:10.0.0.0/16 --mode balanced --acl any
enclave-cli policy create "office LAN" --senders staff --gateway GW001:10.0.0.0/16 --gateway GW002:10.0.0.0/16 --mode ordered --acl any
enclave-cli policy create "office LAN" --senders staff --gateway GW001:10.0.0.0/16 --gateway GW002:10.0.0.0/16 --mode geographic --acl any

# 54. See what deleting a policy would send, then delete it
enclave-cli policy delete "old vpn" --dry-run
enclave-cli policy delete "old vpn"
enclave-cli policy delete --id 17 --dry-run
enclave-cli policy delete --id 17

# 55. Rename a tag and give it a colour
enclave-cli tag set web --name frontend --colour "#2f80ed"

# 56. Require users to be signed in to the Enclave portal
enclave-cli trust create "portal login" --authority portal

# 57. Require a sign-in through a generic OIDC provider, from the example.com domain
enclave-cli trust create "sso" --authority oidc --authority-uri https://sso.example.com --client-id enclave-portal --claim hd=example.com

# 58. Allow Ireland as well as the UK; the blocked range is left as it is
enclave-cli trust update "uk only" --set-allow-country GB --set-allow-country IE
enclave-cli trust update --id 5 --set-allow-country GB --set-allow-country IE

# 59. List the IP-based trust requirements
enclave-cli trust list --type public-ip

# 60. Name systems tagged web or api in the internal zone automatically
enclave-cli dns update-zone internal --set-auto-dns-tags web,api
enclave-cli dns update-zone --id 4 --set-auto-dns-tags web,api

# 61. Add a third database system to db.internal
enclave-cli dns update-hostname db.internal --set-systems ABCDE,FGHIJ,KLMNO
enclave-cli dns update-hostname --id 7 --set-systems ABCDE,FGHIJ,KLMNO

# 62. List every hostname in the internal zone
enclave-cli dns list-hostnames --zone internal
enclave-cli dns list-hostnames --zone-id 4

# 63. Rename the organisation and set its contact details
enclave-cli org update --name "Acme Ltd" --website https://acme.example --phone "+44 20 7946 0000"

# 64. Invite a new administrator, then check the pending invites
enclave-cli org invite alex@example.com && enclave-cli org list-invites

# 65. As a partner, make one of your staff an admin of a customer and turn on auto-sync for that customer
enclave-cli partner customer add-admin "Globex Ltd" --user-id 5b8e1c47-2d93-4f60-a7b1-c04e9d3f6a25 && enclave-cli partner customer enable-auto-sync "Globex Ltd"
enclave-cli partner customer add-admin --org-id 6f1c2a52-8a3e-4d7b-9a51-0c3d2e4f5a6b --user-id 5b8e1c47-2d93-4f60-a7b1-c04e9d3f6a25 && enclave-cli partner customer enable-auto-sync --org-id 6f1c2a52-8a3e-4d7b-9a51-0c3d2e4f5a6b

# 66. Invite someone at the customer to be its admin
enclave-cli partner customer invite "Globex Ltd" --email sam@globex.example

# 67. Log out on a shared machine
enclave-cli logout

# 68. Show the latest activity
enclave-cli log

# 69. Show the last 1000 entries
enclave-cli log --limit 1000

# 70. See what one person changed this week
enclave-cli log --since 7d --user sam@example.com

# 71. Check the last hour for warnings and errors, from a scheduled job
enclave-cli log --since 1h --level warning,error

# 72. Find everything that happened to one system this month
enclave-cli log --since 30d --filter K7P2Q

# 73. See what happened during an incident window
enclave-cli log --since 2026-10-05T09:00 --until 2026-10-05T12:00

# 74. Label each rule so the portal shows what it is for; a label can contain spaces and commas
enclave-cli policy create "reports to db" --senders reports --receivers db --acl "tcp:5432=PostgreSQL" --acl "icmp=Ping, for monitoring"

# 75. Make GW001 a gateway for 2 subnets, each with a name
enclave-cli system update GW001 --enable-gateway-for "10.0.0.0/16=Office LAN" --enable-gateway-for "10.1.0.0/16=Warehouse, ground floor"

# 76. Restrict a key to 2 labelled networks
enclave-cli key update "build agents" --set-allow-ip "203.0.113.0/24=London office" --set-allow-ip "198.51.100.0/24=CI runners"
enclave-cli key update --id 12 --set-allow-ip "203.0.113.0/24=London office" --set-allow-ip "198.51.100.0/24=CI runners"

# 77. Add a range to a gateway policy; 10.0.0.0/16 is given without a label, so it keeps the label it has
enclave-cli policy update "staff to office LAN" --set-subnet-filter 10.0.0.0/16 --set-subnet-filter "10.2.0.0/16=New lab"
enclave-cli policy update --id 64 --set-subnet-filter 10.0.0.0/16 --set-subnet-filter "10.2.0.0/16=New lab"

# 78. Relabel one range and remove the label from another, keeping both ranges
enclave-cli policy update "staff to office LAN" --set-subnet-filter "10.0.0.0/16=Head office" --set-subnet-filter "10.2.0.0/16="

# 79. A label containing "=": the CLI splits at the first one, so the label is "VLAN=20 (finance)"
enclave-cli policy update "staff to office LAN" --set-subnet-filter "10.0.0.0/16=VLAN=20 (finance)" --set-subnet-filter 10.2.0.0/16

# 80. See the ranges and labels an update would send, kept labels included, without sending it
enclave-cli policy update "staff to office LAN" --set-subnet-filter 10.0.0.0/16 --set-subnet-filter 10.3.0.0/16 --dry-run

# 81. Replace a policy's rules and keep the labels on rules that stay; tcp:443 keeps its label, tcp:8443 has none
enclave-cli policy update "build to artifacts" --set-acl tcp:443 --set-acl tcp:8443

# 82. Allow the office range but not the guest Wi-Fi address inside it; the smaller range wins
enclave-cli trust create "office only" --allow-ip "203.0.113.0/24=Office" --block-ip "203.0.113.66/32=Guest Wi-Fi NAT"

# 83. Allow the UK and Ireland, each labelled, and block one range within them
enclave-cli trust create "uk and ie" --allow-country "GB=UK offices" --allow-country "IE=Dublin office" --block-ip "198.51.100.0/24=Shared hosting"

# 84. Block a country; the allowed countries, the blocked range and their labels are left as they are
enclave-cli trust update "uk and ie" --set-block-country "US=No US access"
enclave-cli trust update --id 9 --set-block-country "US=No US access"

# 85. As a partner, add a customer for about 20 systems and a gateway, owned by their IT lead, with your staff kept as admins
enclave-cli partner customer create "Initech" --owner it@initech.example --domain initech.example --systems 20 --gateways 1 --auto-sync

# 86. Move a customer from trial to paid, billed yearly
enclave-cli partner customer convert "Initech" --billing-months 12
enclave-cli partner customer convert --org-id 8d2e4f6a-1b3c-4d5e-9f70-a1b2c3d4e5f6 --billing-months 12

# 87. Revoke the old copies of machines enrolled more than once, after checking which ones match
enclave-cli system list --duplicates
enclave-cli system list --duplicates | enclave-cli system revoke -

# 88. Each week, revoke the old copies of build agents once they have been offline for 7 days
enclave-cli system list --duplicates --tag build --not-seen-for 7d | enclave-cli system revoke -
```
