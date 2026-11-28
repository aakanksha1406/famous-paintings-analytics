# Paintings-Insights

A **MySQL 8 and Power BI** portfolio project exploring how artists are represented across museums and how listed artwork prices vary by artist and canvas size.

| Distinct artworks | Museum-linked artworks | Median listed price |
| ---: | ---: | ---: |
| 14,716 | 4,553 (30.9%) | 365 |

## Dashboard

### Artist Representation & Artwork Pricing

![Power BI dashboard showing artist reach, museum countries, listed prices, and discounts]


Filter by **Artist** or **Art Style** to explore museum reach, concentration at each artist’s leading museum, listed prices at a common canvas size, and discount bands.

## Key findings

- **Artwork volume and museum reach had different leaders.** Pierre-Auguste Renoir led with **469 works**, Claude Monet appeared in the most museums (**27**), and Vincent Van Gogh reached the most countries (**8**). The USA led the country view with **2,672 museum-linked works**.
- **Renoir’s museum representation was more concentrated than Monet’s.** The Barnes Foundation accounted for **51.1%** of Renoir’s linked works (**139 of 272**). Monet’s leading museum accounted for **22.4%** (**43 of 192**).
- **Prices varied across artists at the same size.** At **30 × 40 inches**, Peter Paul Rubens had the highest average listed price (**491.11 across 18 works**) among artists with at least 10 works at that size. Across all sizes, **53.2%** of listings fell in the **250 to under 500** band.
- **The larger canvas usually added the same amount.** Of **4,562 artworks** listed at both **30 × 40** and **36 × 48 inches**, **4,560** were priced exactly **90 units higher** at the larger size.
- **Deep discounts were rare.** Discounts above 50% appeared in **56 listings across 34 artworks**. The maximum was **92%** off the listed regular price.

## SQL analysis

| File | Questions answered |
| --- | --- |
| [`data validation.sql`](./data%20validation.sql) | How many exact duplicates are there? Are any prices missing or nonpositive? Which country labels need standardization? |
| [`Artist Representation.sql`](./Artist%20Representation.sql) | Which artists lead by artwork count, museum count, and country reach? How concentrated is their representation? Which museum countries have the most linked works? |
| [`Artwork Pricing Analysis.sql`](./Artwork%20Pricing%20Analysis.sql) | Which price bands and canvas sizes are most common? Who leads the same-size price comparison? How much does the larger format add for the same artwork? Where are the steepest discounts? |

## Data model and methodology

**Source CSVs → MySQL 8 → Power Query → Power BI**

- **Model.** The report uses four original tables. `artist` and `museum` link to `work`, and `work` links to `product_size`. `canvas_size` provides the size reference for SQL validation.
- **Validation.** Comparing raw and distinct counts identified **60 duplicate artwork rows** and **687 duplicate pricing rows**. The analysis counts artworks by `work_id` and listings by `(work_id, size_id)`. It combines `UK` and `United Kingdom` before reporting geography.
- **Representation.** A windowed sum and `RANK()` calculate the share of each artist’s linked works at their leading museum, retaining ties. Only **30.9%** of distinct works have a recorded museum link.
- **Pricing.** Artist averages use a single canvas size and a 10-work minimum. The paired-size analysis joins listings on `work_id` to compare prices for the same artwork. Prices describe listed offers.

## Reproduce the analysis

1. Load the [Famous Paintings CSVs](https://www.kaggle.com/datasets/mexwell/famous-paintings) into a MySQL 8 working schema. Preserve blank museum IDs as `NULL` and import `size_id` as text.
2. Run the validation script, then the artist and pricing scripts. The validation script includes an `UPDATE` that standardizes the country label in the working `museum` table.
3. Import the four original tables into Power BI, remove exact duplicates in Power Query, and verify the report totals against the figures above.
