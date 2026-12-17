//  SuperTuxKart - a fun racing game with go-kart
//  Arabic learning mode: per-level mastery progress.
//
//  This program is free software; you can redistribute it and/or
//  modify it under the terms of the GNU General Public License
//  as published by the Free Software Foundation; either version 3
//  of the License, or (at your option) any later version.

#ifndef HEADER_LEARNING_PROGRESS_HPP
#define HEADER_LEARNING_PROGRESS_HPP

#include <map>
#include <string>

/** \brief Stars (0-3) earned per curriculum level, saved next to the user config. */
class LearningProgress
{
private:
    static LearningProgress* m_progress;
    std::map<int, int> m_stars;
    bool m_dirty;
    std::string m_path;

    LearningProgress();
    void load();
public:
    static LearningProgress* get()
    {
        if (!m_progress) m_progress = new LearningProgress();
        return m_progress;
    }

    int  getStars(int level_id) const;
    void setStars(int level_id, int stars);
    bool isUnlocked(int level_id) const;
    void save();
};

#endif
