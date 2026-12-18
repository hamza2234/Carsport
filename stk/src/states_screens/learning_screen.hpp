//  SuperTuxKart - a fun racing game with go-kart
//  Arabic learning mode: graded reading exercises.
//
//  This program is free software; you can redistribute it and/or
//  modify it under the terms of the GNU General Public License
//  as published by the Free Software Foundation; either version 3
//  of the License, or (at your option) any later version.

#ifndef HEADER_LEARNING_SCREEN_HPP
#define HEADER_LEARNING_SCREEN_HPP

#include "guiengine/screen.hpp"

namespace GUIEngine { class Widget; }

/**
 * \brief Graded Arabic reading exercises built from the grade-1 book.
 * \ingroup states_screens
 *
 * One level = one letter (shape, short madds, long madds, words). Every level
 * states what the pupil learns and repeats the same items until mastered.
 */
class LearningScreen : public GUIEngine::Screen,
                       public GUIEngine::ScreenSingleton<LearningScreen>
{
    friend class GUIEngine::ScreenSingleton<LearningScreen>;

    int   m_level;
    int   m_question;
    int   m_correct;
    int   m_wrong;
    bool  m_answered;
    bool  m_finished;
    bool  m_race_mode;
    float m_next_in;

    LearningScreen();

    void refresh();
    void show_question();
    void answer(int chosen);
    void finish_level();

public:
    void select_level(int level_index);
    /** Asked by LearningSession when a gift box is collected during a race. */
    void ask_race_question();
    int  get_level() const { return m_level; }

    void init() OVERRIDE;
    void loadedFromFile() OVERRIDE {}
    void eventCallback(GUIEngine::Widget* widget, const std::string& name,
                       const int playerID) OVERRIDE;
    void onUpdate(float dt) OVERRIDE;
};

#endif
