select avg(suma_skladnikow*0.8629) podstawa 
from 
	(select sum(kwota) as suma_skladnikow
	from skladniki_wynagrodzenia skw
	join skladniki sk on skw.id_skladnika = sk.id
	where sk.wliczac_do_podstawy_chorobowego = 'true' 
		and skw.id_wynagrodzenia in
			(select w.id 
			from wynagrodzenia w 
			where w.id_pracownika=1 -- Id pracownika Jan kowalski
			and w.miesiac BETWEEN '2021-08' AND '2022-07') --przedział dat dla miesięcy branych pod uwage do podstawy.
	group by id_wynagrodzenia);