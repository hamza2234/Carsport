#!/usr/bin/env bash
# Copies the Arabic learning mode into a SuperTuxKart checkout.
# Usage: ./apply_to_stk.sh /path/to/stk-code
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
STK="${1:?usage: apply_to_stk.sh /path/to/stk-code}"

cp -r "$HERE/src/learning" "$STK/src/"
cp "$HERE/src/states_screens/learning_screen.cpp" "$HERE/src/states_screens/learning_screen.hpp" "$STK/src/states_screens/"
cp "$HERE/data/gui/screens/learning.stkgui" "$STK/data/gui/screens/"
mkdir -p "$STK/data/learning"
cp -r "$HERE/data/learning/audio" "$STK/data/learning/"

python3 - "$STK" <<'PY'
import re, sys
stk = sys.argv[1]

# 1. main menu button
p = stk + "/data/gui/screens/main_menu.stkgui"
s = open(p, encoding="utf-8").read()
if 'id="learning"' not in s:
    s = s.replace('''            <icon-button id="new"''',
                  '''            <icon-button id="learning" width="128" height="128"
                         icon="gui/icons/menu_story.png" focus_icon="gui/icons/menu_story_focus.png"
                         I18N="Main menu button" text="Learning" word_wrap="true"/>
            <icon-button id="new"''', 1)
    open(p, "w", encoding="utf-8").write(s)

# 2. main menu handler
p = stk + "/src/states_screens/main_menu_screen.cpp"
s = open(p, encoding="utf-8").read()
if "LearningScreen" not in s:
    s = s.replace('#include "states_screens/main_menu_screen.hpp"',
                  '#include "states_screens/main_menu_screen.hpp"\n#include "states_screens/learning_screen.hpp"', 1)
    s = s.replace('''    if(name=="user-id")''',
                  '''    if (name == "learning")
    {
        LearningScreen::getInstance()->select_level(0);
        LearningScreen::getInstance()->push();
        return;
    }

    if(name=="user-id")''', 1)
    open(p, "w", encoding="utf-8").write(s)
# 3. gift boxes become questions
p = stk + "/src/karts/kart.cpp"
s = open(p, encoding="utf-8").read()
if "LearningSession" not in s:
    s = s.replace('#include "karts/kart.hpp"',
                  '#include "karts/kart.hpp"\n#include "learning/learning_session.hpp"', 1)
    s = s.replace('''    case Item::ITEM_BONUS_BOX  :
        {
            m_powerup->hitBonusBox(*item_state);
            break;
        }''','''    case Item::ITEM_BONUS_BOX  :
        {
            if (LearningSession::get()->on_gift_box(this))
                break;
            m_powerup->hitBonusBox(*item_state);
            break;
        }''', 1)
    open(p, "w", encoding="utf-8").write(s)
print("patched main menu and gift boxes")
PY
echo "learning mode applied to $STK"
