from remix.core.cli.main import program


@program.command(name="check-installation")
def program_check_installation():
    """
    Check if remix.core installation was successful.
    """
    try:
        import gamstransfer as gt
    except ImportError:
        gt = None

    try:
        import remix.data as data
    except ImportError:
        data = None

    try:
        import remix.validation as validation
    except ImportError:
        validation = None

    print("*****************************")
    if gt is None:
        print("Critical: GAMS apifiles NOT found.")
    else:
        print("GAMS apifiles found.")

    if data is None:
        print("Optional: remix.data module NOT found. Install with pip isntall remix.data")
    else:
        print("Optional: remix.data module found.")

    if validation is None:
        print("Optional: remix.validation module NOT found. Install with pip isntall remix.validation")
    else:
        print("Optional: remix.validation module found.")
