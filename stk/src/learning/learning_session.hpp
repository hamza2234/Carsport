//  SuperTuxKart - a fun racing game with go-kart
//  Arabic learning mode: turns gift boxes into questions during a race.
//
//  This program is free software; you can redistribute it and/or
//  modify it under the terms of the GNU General Public License
//  as published by the Free Software Foundation; either version 3
//  of the License, or (at your option) any later version.

#ifndef HEADER_LEARNING_SESSION_HPP
#define HEADER_LEARNING_SESSION_HPP

class Kart;

/**
 * \brief Live learning state while a race is running.
 *
 * A gift box no longer gives a random item: it opens the question of the
 * level being practised, and the item is the reward for a right answer.
 */
class LearningSession
{
private:
    static LearningSession* m_session;

    bool  m_active;
    int   m_level;
    int   m_question;
    int   m_correct;
    int   m_wrong;
    bool  m_last_correct;
    Kart* m_kart;

    LearningSession();

public:
    static LearningSession* get()
    {
        if (!m_session) m_session = new LearningSession();
        return m_session;
    }

    void start_level(int level_index);
    void stop();

    bool is_active() const { return m_active; }
    int  get_level() const { return m_level; }
    int  get_correct() const { return m_correct; }
    int  get_wrong() const { return m_wrong; }

    /** Called from Kart::collectedItem; true if a question replaced the box. */
    bool on_gift_box(Kart* kart);
    /** Index of the next question to ask for a level with \a count items. */
    int  next_question(int count);
    void record_answer(bool correct);
    /** Gives the reward of the last answer and resumes the race. */
    void finish_question();
};

#endif
