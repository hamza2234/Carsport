//  SuperTuxKart - a fun racing game with go-kart
//  Arabic learning mode: turns gift boxes into questions during a race.
//
//  This program is free software; you can redistribute it and/or
//  modify it under the terms of the GNU General Public License
//  as published by the Free Software Foundation; either version 3
//  of the License, or (at your option) any later version.

#include "learning/learning_session.hpp"

#include "items/powerup_manager.hpp"
#include "karts/controller/controller.hpp"
#include "karts/kart.hpp"
#include "learning/curriculum_data.hpp"
#include "states_screens/learning_screen.hpp"

LearningSession* LearningSession::m_session = NULL;

// ----------------------------------------------------------------------------
LearningSession::LearningSession()
{
    m_active       = false;
    m_level        = 0;
    m_question     = 0;
    m_correct      = 0;
    m_wrong        = 0;
    m_last_correct = false;
    m_kart         = NULL;
}   // LearningSession

// ----------------------------------------------------------------------------
void LearningSession::start_level(int level_index)
{
    if (level_index < 0 || level_index >= LearningData::g_level_count) return;
    m_active   = true;
    m_level    = level_index;
    m_question = 0;
    m_correct  = 0;
    m_wrong    = 0;
}   // start_level

// ----------------------------------------------------------------------------
void LearningSession::stop()
{
    m_active = false;
    m_kart   = NULL;
}   // stop

// ----------------------------------------------------------------------------
bool LearningSession::on_gift_box(Kart* kart)
{
    if (!m_active || !kart) return false;
    if (kart->getController()->isLocalPlayerController() == false) return false;
    m_kart = kart;
    LearningScreen::getInstance()->ask_race_question();
    return true;
}   // on_gift_box

// ----------------------------------------------------------------------------
int LearningSession::next_question(int count)
{
    if (count <= 0) return 0;
    int index = m_question % count;
    m_question++;
    return index;
}   // next_question

// ----------------------------------------------------------------------------
void LearningSession::record_answer(bool correct)
{
    m_last_correct = correct;
    if (correct) m_correct++;
    else         m_wrong++;
}   // record_answer

// ----------------------------------------------------------------------------
void LearningSession::finish_question()
{
    if (!m_kart) return;
    if (m_last_correct)
        m_kart->setPowerup(PowerupManager::POWERUP_ZIPPER, 1);
}   // finish_question
