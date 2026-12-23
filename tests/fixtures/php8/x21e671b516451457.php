<?php
class Logger
{
    private function log($message) { return implode(',', func_get_args()); }
    private function count($message) { return \func_num_args(); }
    private function second($message) { return FUNC_GET_ARG(1); }
    private function nested($message) { return function () { return func_get_args(); }; }
    private function plain($message) { return $message; }
}

class ChildLogger extends Logger {}