//  SuperTuxKart - a fun racing game with go-kart
//  Arabic learning mode: per-level mastery progress.
//
//  This program is free software; you can redistribute it and/or
//  modify it under the terms of the GNU General Public License
//  as published by the Free Software Foundation; either version 3
//  of the License, or (at your option) any later version.

#include "learning/learning_progress.hpp"

#include <fstream>
#include <sstream>

#include "io/file_manager.hpp"

LearningProgress* LearningProgress::m_progress = NULL;

// ----------------------------------------------------------------------------
LearningProgress::LearningProgress() : m_dirty(false)
{
    m_path = file_manager->getUserConfigFile("learning_progress.txt");
    load();
}   // LearningProgress

// ----------------------------------------------------------------------------
void LearningProgress::load()
{
    std::ifstream in(m_path.c_str());
    if (!in.is_open()) return;
    int id = 0, stars = 0;
    while (in >> id >> stars)
        m_stars[id] = stars;
}   // load

// ----------------------------------------------------------------------------
int LearningProgress::getStars(int level_id) const
{
    std::map<int, int>::const_iterator it = m_stars.find(level_id);
    return it == m_stars.end() ? 0 : it->second;
}   // getStars

// ----------------------------------------------------------------------------
void LearningProgress::setStars(int level_id, int stars)
{
    if (getStars(level_id) >= stars) return;
    m_stars[level_id] = stars;
    m_dirty = true;
    save();
}   // setStars

// ----------------------------------------------------------------------------
bool LearningProgress::isUnlocked(int level_id) const
{
    // The first level is always open, the next one opens after one star.
    if (level_id <= 1) return true;
    return getStars(level_id - 1) > 0;
}   // isUnlocked

// ----------------------------------------------------------------------------
void LearningProgress::save()
{
    if (!m_dirty) return;
    std::ofstream out(m_path.c_str());
    if (!out.is_open()) return;
    for (std::map<int, int>::const_iterator it = m_stars.begin();
         it != m_stars.end(); ++it)
    {
        out << it->first << ' ' << it->second << '\n';
    }
    m_dirty = false;
}   // save
