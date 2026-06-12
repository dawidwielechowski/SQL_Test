with 
--zwraca id wynagrodzen pracownika
idWynagrodzenPracownika as (
    select w.id 
	from wynagrodzenia w 
	where w.id_pracownika = 1 -- Id pracownika Jan kowalski
	and w.miesiac between '2021-08' and '2022-07' -- ostatnie 12 miesiecy
),

--zwraca sumy skladnikow wskazanych wynagrodzen
kwotyWynagrodzenPracownika as (
    select sum(kwota) as suma_skladnikow
	from skladniki_wynagrodzenia skw
	join skladniki sk on skw.id_skladnika = sk.id
	where sk.wliczac_do_podstawy_chorobowego = 'true' 
		and skw.id_wynagrodzenia in (select id from idWynagrodzenPracownika)
	group by id_wynagrodzenia
)

select round(avg(suma_skladnikow*0.8629),2) podstawa from kwotyWynagrodzenPracownika;