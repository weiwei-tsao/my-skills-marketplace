BATCH_SIZE = 200


def chunks(items):
    for i in range(0, len(items), BATCH_SIZE):
        yield items[i:i + BATCH_SIZE]
