create or replace database data_pipeline;

create or replace schema data_schema;

create or replace warehouse data_pipe
with warehouse_size = 'xsmall'
auto_suspend = 60
auto_resume = true;

use database data_pipeline;

use schema data_schema;

create or replace table iris_data (
    sepal_length float,
    sepal_width float,
    petal_length float,
    petal_width float,
    species string
);

create or replace table nobel_laureates (
    id string,
    firstname string,
    surname string,
    born string,
    died string,
    borncountry string,
    borncountrycode string,
    borncity string,
    diedcountry string,
    diedcountrycode string,
    diedcity string,
    gender string,
    prizes variant
);

create or replace file format csv_format
type = 'csv'
field_optionally_enclosed_by = '"'
skip_header = 1;

create or replace stage s3_stage
url = 's3://tapasya-data-pipeline-bucket-updated/'
credentials = (
    aws_key_id = 'akiasqpyqbbc34p5mwb5'
    aws_secret_key = '8jbfwsrlzxpzfrbvxsxr08ibyehmn76s+omtp1bs'
)
file_format = csv_format;

list @s3_stage;

copy into iris_data
from @s3_stage/dataset1.csv
file_format = (format_name = csv_format);

copy into nobel_laureates
from @s3_stage/dataset2.csv
file_format = (format_name = csv_format);

select * from iris_data;

select * from nobel_laureates;

create or replace view laureates_by_country as
select
    borncountry,
    count(*) as laureate_count
from nobel_laureates
group by borncountry
order by laureate_count desc;

create or replace view iris_summary as
select
    species,
    avg(sepal_length) as avg_sepal_length,
    avg(petal_length) as avg_petal_length
from iris_data
group by species;

select * from iris_summary;

select * from laureates_by_country;