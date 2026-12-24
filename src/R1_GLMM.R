# Required packages
library(lme4)
library(dplyr)
library(tibble)
library(ggplot2)


# 1. Import phenotype data --------------------------------

df <- read.csv("Oka_RIR_2017_Fid_Mid.csv", header = TRUE)

head(df)

# Rename columns
df <- df %>%
  dplyr::rename(
    pecking = Peck,
    father_id = Oka_RIR_2017_F_id,
    mother_id = Oka_RIR_2017_M_id
  )


# 2. Fit a generalized linear mixed model (GLMM) ----------

# Estimate paternal and maternal random effects
model <- glmer(
  pecking ~ 1 + (1 | father_id) + (1 | mother_id),
  data = df,
  family = binomial
)

summary(model)

# Inspect random effects
ranef(model)$father_id
ranef(model)$mother_id


# 3. Extract parental random effects ----------------------

# Paternal random effects
father_effects <- ranef(model)$father_id %>%
  tibble::rownames_to_column("parent_id") %>%
  dplyr::rename(effect = `(Intercept)`) %>%
  dplyr::mutate(parent_sex = "Father")

# Maternal random effects
mother_effects <- ranef(model)$mother_id %>%
  tibble::rownames_to_column("parent_id") %>%
  dplyr::rename(effect = `(Intercept)`) %>%
  dplyr::mutate(parent_sex = "Mother")

# Combine paternal and maternal effects
parent_effects <- dplyr::bind_rows(
  father_effects,
  mother_effects
)

# Order parents by estimated random effect
parent_effects <- parent_effects %>%
  dplyr::group_by(parent_sex) %>%
  dplyr::mutate(
    parent_id_ordered = reorder(parent_id, effect)
  ) %>%
  dplyr::ungroup()


# 4. Visualize parental random effects --------------------

p <- ggplot(
  parent_effects,
  aes(x = parent_id_ordered, y = effect)
) +
  geom_col(fill = "gray50") +
  coord_flip() +
  facet_wrap(
    ~ parent_sex,
    ncol = 1,
    scales = "free_y"
  ) +
  geom_hline(
    yintercept = 0,
    linetype = "dashed"
  ) +
  labs(
    title = "Random effects of parents on abnormal behavior",
    x = "Parent ID",
    y = "Random effect (log-odds scale)"
  ) +
  theme_minimal() +
  theme(
    strip.text = element_text(size = 12),
    axis.text.y = element_blank(),
    axis.ticks.y = element_blank()
  )

print(p)



