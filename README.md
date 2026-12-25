# Famous Paintings | Museum Reach & Canvas Pricing

**Monet has 91 fewer works than Renoir in this catalog, yet appears in nearly twice as many museums. And when the same artwork is listed in two common canvas sizes, the larger format costs exactly 90 more in 99.96% of matched cases.**

This MySQL 8 and Power BI project explores two questions: how widely are artists represented across museums, and how much do canvas size and artist matter when comparing listed prices? 

| Distinct artworks | Museum-linked artworks | Median listed price |
| ---: | ---: | ---: |
| 14,716 | 4,553 (30.9%) | 365 |

### 1. Renoir leads in volume. Monet leads in museums. Van Gogh leads in countries.

| Artist | Cataloged works | Recorded museums | Share at leading museum |
| --- | ---: | ---: | ---: |
| Pierre-Auguste Renoir | 469 | 14 | 51.1% (139 of 272 linked works) |
| Claude Monet | 378 | 27 | 22.4% (43 of 192 linked works) |

The Barnes Foundation alone accounts for more than half of Renoir’s linked works. Monet’s works are spread across more institutions, while Van Gogh has the widest geographic reach at **eight countries**. Those three leaders show why catalog volume, museum reach, and country reach each deserve their own measure. The USA leads the country view with **2,672 museum-linked works**.

### 2. For this size change, the catalog almost always adds $90

I matched **4,562 artworks** available in both **30 × 40** and **36 × 48 inches**. The larger format cost exactly **$90 more** for **4,560 artworks**. Matching on the artwork keeps the comparison between two listings of the same work.

Holding size fixed answers a different question. At **30 × 40 inches**, Peter Paul Rubens had the highest average listed price, **$491.11**, among artists with at least 10 works offered in that format.


## Power BI dashboard

[Artist Representation and Artwork Pricing dashboard showing museum reach, artist price comparisons, and discount bands]
<img width="1191" height="671" alt="image" src="https://github.com/user-attachments/assets/c658959a-3839-4e4c-9324-c192cb56e4d4" />


Use the **Artist** and **Art Style** slicers to explore museum reach and pricing. The fixed-size price chart compares eligible artists at **30 × 40 inches**.



## SQL analysis

| File | Questions answered |
| --- | --- |
| [`data validation.sql`](./data%20validation.sql) | How many exact duplicates are there? Are any prices missing or nonpositive? Which country labels need standardization? |
| [`Artist Representation.sql`](./Artist%20Representation.sql) | Which artists lead by artwork count, museum count, and country reach? How concentrated is their representation? Which museum countries have the most linked works? |
| [`Artwork Pricing Analysis.sql`](./Artwork%20Pricing%20Analysis.sql) | Which price bands and canvas sizes are most common? Who leads the same-size price comparison? How much does the larger format add for the same artwork? Where are the steepest discounts? |


## Project Architecture

**Source CSVs → MySQL 8 → Power Query → Power BI**

| Stage | What happens |
| --- | --- |
| **Source data** | The original Famous Paintings CSVs are loaded into MySQL. |
| **SQL analysis** | MySQL scripts check for duplicates and invalid prices, standardize museum country labels, and analyze artist reach and listed prices. |
| **Data preparation** | Power BI imports the original `artist`, `museum`, `work`, and `product_size` tables from MySQL. Power Query removes exact duplicates and sets the data types. |
| **Reporting** | The Power BI dashboard lets viewers filter by artist and art style to explore museum reach, listed prices, and discounts. |

### Power BI Data Model

| One side | Many side | Join key |
| --- | --- | --- |
| Artist | Work | `artist_id` |
| Museum | Work | `museum_id` |
| Work | Product Size | `work_id` |

Each artwork is counted once using `work_id`. Each price listing is counted
once per `(work_id, size_id)`, so an artwork can have multiple canvas options.
The `canvas_size` table serves as a SQL reference for size labels and dimensions.

