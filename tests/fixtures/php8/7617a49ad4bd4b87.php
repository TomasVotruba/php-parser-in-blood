<?php
try {
    doSomething();
} catch (NonUniqueResultException|EntityNotFoundException) {
    return null;
} catch (Throwable $throwable) {
    throw $throwable;
}
