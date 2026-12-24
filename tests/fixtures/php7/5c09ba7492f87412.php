<?php
namespace App;

use Symfony\Component\Console\Command\Command;
use Symfony\Contracts\EventDispatcher\EventSubscriberInterface;

abstract class BaseCommand extends Command {}

class ImportCommand extends BaseCommand {}

interface AuditableInterface extends LoggableInterface {}

class Lead implements AuditableInterface {}

class Listener implements EventSubscriberInterface {}

class Plain {}