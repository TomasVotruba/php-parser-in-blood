<?php
	$a = match ( $x ) {
		1 , 2 => 'low' ,
		3 => 'mid' ,
		default => 'high' ,
	} ;
	match ( true ) { } ;
	