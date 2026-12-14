from skills import SKILL_ALIASES, SKILLS, extract_skills


def test_skill_list_keeps_original_23_first():
    assert SKILLS[:5] == ["Python", "Java", "SQL", "C++", "Machine Learning"]
    assert len(SKILLS) == len(SKILL_ALIASES) > 23


def test_aliases_map_to_canonical_skill():
    assert extract_skills("Worked with K8s, EKS and reactjs on EC2") == ["React", "Kubernetes", "AWS"]


def test_typo_in_long_alias_is_matched():
    assert extract_skills("Built apps with Kubernates and Javascrpt") == ["JavaScript", "Kubernetes"]


def test_short_words_are_never_fuzzy_matched():
    # "API" must not become "AI" and "Jira" must not become "Java"
    assert extract_skills("Wrote API docs and Jira tickets") == ["Jira"]


def test_ai_and_java_whole_word_rules_still_hold():
    assert extract_skills("maintain the process") == []
    assert extract_skills("JavaScript developer") == ["JavaScript"]


def test_fuzzy_can_be_turned_off():
    assert extract_skills("Built apps with Kubernates", fuzzy=False) == []
