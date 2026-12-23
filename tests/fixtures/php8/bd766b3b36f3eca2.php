<?php
class ApiMetadataDriver
{
    private ?ClassMetadata $metadata = null;

    public function load()
    {
        $local = $this->metadata;
    }
}