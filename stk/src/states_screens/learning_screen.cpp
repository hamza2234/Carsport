//  SuperTuxKart - a fun racing game with go-kart
//  Arabic learning mode: graded reading exercises.
//
//  This program is free software; you can redistribute it and/or
//  modify it under the terms of the GNU General Public License
//  as published by the Free Software Foundation; either version 3
//  of the License, or (at your option) any later version.

#include "states_screens/learning_screen.hpp"

#include <string>

#include "audio/sfx_manager.hpp"
#include "guiengine/engine.hpp"
#include "guiengine/widget.hpp"
#include "guiengine/widgets/button_widget.hpp"
#include "guiengine/widgets/label_widget.hpp"
#include "guiengine/widgets/progress_bar_widget.hpp"
#include "learning/curriculum_data.hpp"
#include "learning/learning_progress.hpp"
#include "learning/learning_session.hpp"
#include "race/race_manager.hpp"
#include "states_screens/state_manager.hpp"
#include "utils/string_utils.hpp"
#include "utils/translation.hpp"

using namespace GUIEngine;
using irr::core::stringw;

static const char* const OPTION_IDS[3] = { "opt0", "opt1", "opt2" };

// ----------------------------------------------------------------------------
LearningScreen::LearningScreen() : Screen("learning.stkgui")
{
    m_level    = 0;
    m_question = 0;
    m_correct  = 0;
    m_wrong    = 0;
    m_answered  = false;
    m_finished  = false;
    m_race_mode = false;
    m_next_in   = 0.0f;
}   // LearningScreen

// ----------------------------------------------------------------------------
void LearningScreen::select_level(int level_index)
{
    if (level_index < 0) level_index = 0;
    if (level_index >= LearningData::g_level_count)
        level_index = LearningData::g_level_count - 1;
    m_level    = level_index;
    m_question = 0;
    m_correct  = 0;
    m_wrong    = 0;
    m_answered = false;
    m_finished = false;
    m_next_in  = 0.0f;
}   // select_level

// ----------------------------------------------------------------------------
void LearningScreen::ask_race_question()
{
    LearningSession* session = LearningSession::get();
    m_race_mode = true;
    m_level     = session->get_level();
    m_finished  = false;
    m_correct   = 0;
    m_wrong     = 0;
    const LearningLevel& level = LearningData::g_levels[m_level];
    m_question  = session->next_question(level.m_question_count);
    push();
}   // ask_race_question

// ----------------------------------------------------------------------------
void LearningScreen::init()
{
    Screen::init();
    refresh();
}   // init

// ----------------------------------------------------------------------------
void LearningScreen::refresh()
{
    const LearningLevel& level = LearningData::g_levels[m_level];

    stringw header = StringUtils::utf8ToWide(level.m_title);
    header += L"  -  ";
    header += (_("Level %d", m_level + 1));

    LabelWidget* title = getWidget<LabelWidget>("title");
    if (title) title->setText(header, true);

    LabelWidget* objective = getWidget<LabelWidget>("objective");
    if (objective)
    {
        stringw what = (_("What you learn: "));
        what += StringUtils::utf8ToWide(level.m_objective);
        objective->setText(what, true);
    }

    ProgressBarWidget* progress = getWidget<ProgressBarWidget>("progress");
    if (progress)
    {
        float ratio = level.m_question_count > 0
                    ? float(m_question) / float(level.m_question_count) : 0.0f;
        progress->setValue(ratio * 100.0f);
    }

    LabelWidget* score = getWidget<LabelWidget>("score");
    if (score)
    {
        stringw s = (_("Correct: "));
        s += StringUtils::utf8ToWide(StringUtils::toString(m_correct));
        s += L"   ";
        s += (_("Mistakes: "));
        s += StringUtils::utf8ToWide(StringUtils::toString(m_wrong));
        score->setText(s, true);
    }

    if (m_finished)
        finish_level();
    else
        show_question();
}   // refresh

// ----------------------------------------------------------------------------
void LearningScreen::show_question()
{
    const LearningLevel& level = LearningData::g_levels[m_level];
    if (m_question >= level.m_question_count)
    {
        m_finished = true;
        finish_level();
        return;
    }
    const LearningQuestion& q = level.m_questions[m_question];

    LabelWidget* question = getWidget<LabelWidget>("question");
    if (question) question->setText(StringUtils::utf8ToWide(q.m_say), true);

    for (int i = 0; i < 3; i++)
    {
        ButtonWidget* button = getWidget<ButtonWidget>(OPTION_IDS[i]);
        if (button)
        {
            button->setLabel(StringUtils::utf8ToWide(q.m_options[i]));
            button->setActive(true);
        }
    }

    LabelWidget* feedback = getWidget<LabelWidget>("feedback");
    if (feedback) feedback->setText("", true);

    m_answered = false;
    m_next_in  = 0.0f;

    if (q.m_audio && q.m_audio[0])
        SFXManager::get()->quickSound(std::string(q.m_audio));
}   // show_question

// ----------------------------------------------------------------------------
void LearningScreen::answer(int chosen)
{
    if (m_answered || m_finished) return;
    const LearningLevel& level = LearningData::g_levels[m_level];
    const LearningQuestion& q = level.m_questions[m_question];

    m_answered = true;
    LabelWidget* feedback = getWidget<LabelWidget>("feedback");

    if (m_race_mode)
    {
        bool ok = (chosen == q.m_answer);
        LearningSession::get()->record_answer(ok);
        if (feedback)
        {
            if (ok)
                feedback->setText(_("Well done! Take the boost."), true);
            else
            {
                stringw wrong = _("Try again. The answer is: ");
                wrong += StringUtils::utf8ToWide(q.m_options[q.m_answer]);
                feedback->setText(wrong, true);
            }
        }
        m_next_in = ok ? 0.9f : 1.6f;
        for (int i = 0; i < 3; i++)
        {
            ButtonWidget* b = getWidget<ButtonWidget>(OPTION_IDS[i]);
            if (b) b->setActive(false);
        }
        return;
    }

    if (chosen == q.m_answer)
    {
        m_correct++;
        if (feedback)
            feedback->setText((_("Well done!")), true);
        SFXManager::get()->quickSound("learning/audio/praise_batal.ogg");
        m_next_in = 0.9f;
    }
    else
    {
        m_wrong++;
        if (feedback)
        {
            stringw wrong = (_("Try again. The answer is: "));
            wrong += StringUtils::utf8ToWide(q.m_options[q.m_answer]);
            feedback->setText(wrong, true);
        }
        SFXManager::get()->quickSound("learning/audio/praise_mumtaz.ogg");
        // A wrong answer repeats the same item instead of moving on.
        m_next_in = 1.6f;
        m_question--;
    }

    m_question++;
    if (m_question > level.m_question_count)
        m_question = level.m_question_count;

    LabelWidget* score = getWidget<LabelWidget>("score");
    if (score)
    {
        stringw s = (_("Correct: "));
        s += StringUtils::utf8ToWide(StringUtils::toString(m_correct));
        s += L"   ";
        s += (_("Mistakes: "));
        s += StringUtils::utf8ToWide(StringUtils::toString(m_wrong));
        score->setText(s, true);
    }

    for (int i = 0; i < 3; i++)
    {
        ButtonWidget* button = getWidget<ButtonWidget>(OPTION_IDS[i]);
        if (button) button->setActive(false);
    }
}   // answer

// ----------------------------------------------------------------------------
void LearningScreen::finish_level()
{
    const LearningLevel& level = LearningData::g_levels[m_level];
    int total = level.m_question_count > 0 ? level.m_question_count : 1;
    int stars = 0;
    if (m_correct * 10 >= total * 9)      stars = 3;
    else if (m_correct * 10 >= total * 7) stars = 2;
    else if (m_correct * 10 >= total * 5) stars = 1;

    LearningProgress::get()->setStars(level.m_id, stars);

    LabelWidget* question = getWidget<LabelWidget>("question");
    if (question)
    {
        stringw done = (_("Level finished! Stars: "));
        done += StringUtils::utf8ToWide(StringUtils::toString(stars));
        done += L" / 3";
        question->setText(done, true);
    }
    LabelWidget* feedback = getWidget<LabelWidget>("feedback");
    if (feedback)
        feedback->setText(StringUtils::utf8ToWide(level.m_objective), true);

    for (int i = 0; i < 3; i++)
    {
        ButtonWidget* button = getWidget<ButtonWidget>(OPTION_IDS[i]);
        if (button) button->setActive(false);
    }
    if (stars > 0)
        SFXManager::get()->quickSound("learning/audio/praise_raay.ogg");
}   // finish_level

// ----------------------------------------------------------------------------
void LearningScreen::onUpdate(float dt)
{
    Screen::onUpdate(dt);
    if (m_race_mode)
    {
        if (!m_answered) return;
        m_next_in -= dt;
        if (m_next_in <= 0.0f)
        {
            m_answered  = false;
            m_race_mode = false;
            LearningSession::get()->finish_question();
            StateManager::get()->escapePressed();
        }
        return;
    }
    if (m_finished || !m_answered) return;
    m_next_in -= dt;
    if (m_next_in <= 0.0f)
    {
        m_answered = false;
        if (m_question >= LearningData::g_levels[m_level].m_question_count)
        {
            m_finished = true;
            finish_level();
        }
        else
            show_question();
        ProgressBarWidget* progress = getWidget<ProgressBarWidget>("progress");
        if (progress)
        {
            float ratio = float(m_question) /
                          float(LearningData::g_levels[m_level].m_question_count);
            progress->setValue(ratio * 100.0f);
        }
    }
}   // onUpdate

// ----------------------------------------------------------------------------
void LearningScreen::eventCallback(Widget* widget, const std::string& name,
                                   const int playerID)
{
    if (name == "back")
    {
        StateManager::get()->escapePressed();
        return;
    }
    if (name == "opt0") { answer(0); return; }
    if (name == "opt1") { answer(1); return; }
    if (name == "opt2") { answer(2); return; }
    if (name == "start_race")
    {
        LearningSession::get()->start_level(m_level);
        StateManager::get()->enterGameState();
        RaceManager::get()->startSingleRace("olivermath", 2, false);
        return;
    }
    for (int u = 0; u < 6; u++)
    {
        if (name == "unit" + StringUtils::toString(u))
        {
            select_level(LearningData::g_unit_first_level[u]);
            refresh();
            return;
        }
    }
    if (name == "replay")
    {
        select_level(m_level);
        refresh();
        return;
    }
    if (name == "next_level")
    {
        if (LearningProgress::get()->isUnlocked(m_level + 2))
        {
            select_level(m_level + 1);
            refresh();
        }
        return;
    }
    if (name == "prev_level")
    {
        select_level(m_level - 1);
        refresh();
        return;
    }
}   // eventCallback
