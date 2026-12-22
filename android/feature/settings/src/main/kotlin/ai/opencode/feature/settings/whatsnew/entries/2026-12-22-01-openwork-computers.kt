package ai.opencode.feature.settings.whatsnew.entries

import ai.opencode.core.strings.localized
import ai.opencode.core.ui.ThisDevice
import ai.opencode.feature.settings.R
import ai.opencode.feature.settings.whatsnew.WhatsNewEntry
import ai.opencode.feature.settings.whatsnew.WhatsNewShipped

internal val WhatsNewShipped.openworkComputers: WhatsNewEntry
    get() = WhatsNewEntry.feature(
        id = "openwork-computers",
        day = "2026-12-22",
        title = localized(R.string.settings_whatsnew_action_manage_servers),
        symbol = "laptopcomputer",
        tint = WhatsNewEntry.Tint.gray,
        summary = localized(R.string.settings_whatsnew_entry_server_switcher_summary),
        details = listOf(
            localized(R.string.settings_pairing_computer_hint, "opencode pair --remote"),
            localized(R.string.settings_whatsnew_entry_server_switcher_detail_2, ThisDevice.name),
        ),
        example = localized(R.string.settings_whatsnew_entry_server_switcher_example),
        tryIt = WhatsNewEntry.Destination.servers,
    )
