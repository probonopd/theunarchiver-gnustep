/*
 * Copyright (c) 2026 Simon Peter
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

#ifndef THEUNARCHIVER_METRICS_H
#define THEUNARCHIVER_METRICS_H

#import <AppKit/AppKit.h>

/*
 * Global appearance metrics for the theme, following documented HIG values.
 * These values MUST be used wherever possible, e.g., for alert panels, dialogs, and other window types.
 * Do NOT hardcode any layout values in the code, use these constants or create additional ones here instead.
 */

// Window dimensions
static const float METRICS_WIN_MIN_WIDTH = 500.0;
static const float METRICS_WIN_MIN_HEIGHT = 100.0;

// Vertical spacing between multiple buttons shall be 12px
static const float METRICS_BUTTON_VERT_INTERSPACE = 12.0;
// Horizontal spacing between multiple buttons shall be 12px (leave at least 12px between buttons)
static const float METRICS_BUTTON_HORIZ_INTERSPACE = 12.0;

// Normal buttons shall always be 20px high (resize any buttons requested to be 19-24px high to be 20px)
static const float METRICS_BUTTON_HEIGHT = 20.0;

// Standard minimum button width shall be 100px to leave ~24px of space on
// each side of the button text inside the pill shape.
static const float METRICS_BUTTON_MIN_WIDTH = 100.0;

// Margin between content and window edge shall be 15px at the top, 24px at the sides, and 20px at the bottom
static const float METRICS_CONTENT_TOP_MARGIN = 15.0;
static const float METRICS_CONTENT_SIDE_MARGIN = 24.0;
static const float METRICS_CONTENT_BOTTOM_MARGIN = 20.0;

// Radio buttons and checkboxes shall be 18x18px
static const float METRICS_RADIO_BUTTON_SIZE = 18.0;
// Line spacing for the label text of radio buttons and checkboxes shall be 20px (baseline to baseline, not whitespace)
static const float METRICS_RADIO_BUTTON_LINE_SPACING = 20.0;

// Text input fields shall be 22px high
static const float METRICS_TEXT_INPUT_FIELD_HEIGHT = 22.0;

// Tabs shall be 30px high
static const float METRICS_TAB_HEIGHT = 30.0;

// Spacing:
// - 8px: Between a control and its text label or icon.
static const float METRICS_SPACE_8 = 8.0;
// - 12px: Horizontally between push/pop-up buttons, text input fields, labels for control groups, subgroups, and tab control and window top.
static const float METRICS_SPACE_12 = 12.0;
// - 16px: Between group box edges and enclosed controls, between primary control groups, and top edge of window and topmost controls.
static const float METRICS_SPACE_16 = 16.0;
// - 20px: Between window bottom edge and enclosed controls, among control groups without group boxes, and between radio button/checkbox label baselines.
static const float METRICS_SPACE_20 = 20.0;
// - 24px: Between window edges and enclosed controls, and between inset tab panes and window edges.
static const float METRICS_SPACE_24 = 24.0;

#endif // THEUNARCHIVER_METRICS_H