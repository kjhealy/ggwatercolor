# paper themes validate the texture

    Code
      theme_paper(texture = 2)
    Condition
      Error in `theme_paper()`:
      ! `texture` must be between 0 and 1, not 2.
    Code
      theme_paper(paper = 1)
    Condition
      Error in `theme_paper()`:
      ! `paper` must be a single colour or the name of a paper, not a number.
    Code
      theme_paper_void(texture = "rough")
    Condition
      Error in `theme_paper_void()`:
      ! `texture` must be a single number, not a string.

