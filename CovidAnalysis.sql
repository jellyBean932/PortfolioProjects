use covid_project;

select location, date, total_cases, new_cases, total_deaths, population
from covid_project.coviddeaths
where continent <> '';
order by 1, 2;

/* Calculation of Percentage of Death from Total cases in India. Shows the likelihood of death if one was to contract covid in India*/

select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as Likelihood_Percent
from covid_project.coviddeaths
where location = 'India'
order by 1, 2;

/*	Looking at the total cases vs population. Shows the percentage of population infected in India	*/
select location, date,  population, total_cases, (total_cases/population)*100 as Population_Infected_Percentage
from covid_project.coviddeaths
where location = 'India'
order by 1, 2;

/*	Looking at which countries have the highest infection rate compared to population	*/
select location, population, Max(total_cases) as Highest_Infection_Count, Max((total_cases/population)*100) as Population_Infected_Percentage
from covid_project.coviddeaths
where continent <> ''
group by location, population
order by 4 desc;

/*	Looking at countries with the highest death count compared to population	*/
select location, Max(total_deaths) as Highest_Death_Count
from covid_project.coviddeaths
where continent <> '';

/*	Looking at the highest death counts broken down by continent */

select location, max(total_deaths) as Highest_Death_Count
from covid_project.coviddeaths
where continent = ''
group by (location)
order by 2 desc;

/*	Global Numbers for Total Deaths vs Total Cases	*/

select sum(new_cases) as total_cases, sum(new_deaths) as total_deaths, (sum(new_deaths)/sum(new_cases))*100 as DeathPercentage
from covid_project.coviddeaths
where continent <> '';

/*Creating a rolling count for new vaccinations and Percentage of population that is vaccinated based on countries*/

with popvsvac(continent, location, date, population, new_vaccinations, Rolling_Vaccination_Count)
as
(
select deaths.continent, deaths.location, deaths.date, deaths.population, vaccine.new_vaccinations,
sum(vaccine.new_vaccinations) over (partition by deaths.location order by deaths.location, deaths.date) as Rolling_Vaccination_Count
from covid_project.coviddeaths deaths
join covid_project.covidvaccinations vaccine
on deaths.location = vaccine.location
and deaths.date = vaccine.date
where deaths.continent <> ''
)

select *, (Rolling_Vaccination_Count/Population)*100 as Percentage_Vaccinated
from popvsvac;

/*	Using temp Tables	*/

drop table if exists Rolling_Vaccine_Table;
create temporary table Rolling_Vaccine_Table as
select deaths.continent, deaths.location, deaths.date, deaths.population, vaccine.new_vaccinations,
sum(vaccine.new_vaccinations) over (partition by deaths.location order by deaths.location, deaths.date) as Rolling_Vaccine_Count 
from covid_project.coviddeaths deaths
join covid_project.covidvaccinations vaccine
on deaths.location = vaccine.location
and deaths.date = vaccine.date
where deaths.continent <> '';

select *, Rolling_Vaccine_Count/population as Percentage_Vaccinated
from Rolling_Vaccine_Table;

/*	Creating a view to look at total new_vaccinations based on country	*/

create view Percentage_Vaccinated as
select deaths.continent, deaths.location, deaths.date, deaths.population, vaccine.new_vaccinations,
sum(vaccine.new_vaccinations) over (partition by deaths.location order by deaths.location, deaths.date) as Rolling_Vaccine_Count 
from covid_project.coviddeaths deaths
join covid_project.covidvaccinations vaccine
on deaths.location = vaccine.location
and deaths.date = vaccine.date
where deaths.continent <> '';

select *
from percentage_vaccinated;