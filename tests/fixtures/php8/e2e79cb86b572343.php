<?php
class OrderService
{
    public function boot($other)
    {
        $local = $other->getUser();
    }

    private function getUser(): User
    {
    }
}