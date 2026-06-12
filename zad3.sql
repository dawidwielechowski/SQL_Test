with 
--zwraca miesiace z liczba dni nieobecnosci pracownika
nieobecnosciPracownika as (
    select 
        id_pracownika,
        TO_CHAR(data_poczatkowa, 'YYYY-MM') miesiac,
        sum(data_koncowa - data_poczatkowa + 1) dni_nieobecnosci
    from 
        nieobecnosci
    group by
        id_pracownika,
        TO_CHAR(data_poczatkowa, 'YYYY-MM')
),

--szczegolowe informacje o wynagrodzeniu
szczegolyWynagrodzenia as (
	select 
	    wyn.id_pracownika,
	    wyn.miesiac,
		wyn.id as id_wyn,
	    coalesce(np.dni_nieobecnosci, 0) as dni_nieobecnosci,
		skw.id,
		skw.kwota,
		sk.proporcjonalny_do_przepracowanych_dni as proporcjonalny
	from wynagrodzenia wyn 
	join skladniki_wynagrodzenia skw on skw.id_wynagrodzenia = wyn.id
	join skladniki sk on sk.id = skw.id_skladnika
	left join nieobecnosciPracownika np on np.id_pracownika = wyn.id_pracownika and np.miesiac = wyn.miesiac
	where wyn.id_pracownika = 3 -- pracownik o id=3 (Zofia Radomska)
	and wyn.miesiac between '2021-08' and '2022-07' -- wynagrodzenia z 12 miesiecy poprzedzajacych nieobecnosc
	and sk.wliczac_do_podstawy_chorobowego='true'
	order by miesiac asc
),

--zwraca przeliczone i zsumowane wynagordzenie dla kazdego z miesiecy
wynagrodzeniaPoPrzeliczeniu as(
SELECT 
    miesiac,
	sum
	(
		CASE 
	        WHEN proporcjonalny = 'true' AND dni_nieobecnosci > 0 AND dni_nieobecnosci < 30 
			THEN (kwota / (30.0 - dni_nieobecnosci)) * 30.0
			ELSE kwota
	    END
	) as kwota_po_przeliczeniu,
	dni_nieobecnosci
FROM szczegolyWynagrodzenia
group by id_wyn,miesiac,dni_nieobecnosci
order by miesiac asc
)

select round(avg(kwota_po_przeliczeniu*0.8629),2) podstawa 
from wynagrodzeniaPoPrzeliczeniu
where dni_nieobecnosci <=15;