<?php
$pure = #[Pure] function () {};
$both = /* note */ #[A]
    #[B( 1 )]   static   function ( $a ) use ( $b ) : int { return $a; };
$arrow = #[A] fn() => 1;
$staticArrow = #[A] static fn() => 1;
array_map(#[Pure] fn($item) => $item * 2, $items);
#[Attribute(callback: #[Inner] static fn() => null)]
function foo() {}
