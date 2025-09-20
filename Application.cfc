component {
    this.name = "LegacyOrderSystem";
    this.sessionManagement = true;
    this.sessionTimeout = createTimeSpan(0,2,0,0);
    this.clientManagement = false;
    this.setDomainCookies = false;

	this.javaSettings = {
		loadPaths               : [ expandPath( "./lib/" ) ],
		loadColdFusionClassPath : true,
		reloadOnChange          : false
	};

    this.datasource = "orderdb";

    this.datasources = {
        "orderdb" = {
            class = "org.sqlite.JDBC",
            url = "jdbc:sqlite:#expandPath('./database/data.sqlite')#"
        }
    };

    function onApplicationStart() {
        application.datasource = "orderdb";
        return true;
    }

    function onRequestStart(string targetPage) {

        if ( !targetPage contains "setup.cfm" ) {
            if ( checkDatabaseSetup() ) {
                return true;
            } else {
                location( "setup.cfm" );
                abort;
            }
        }

        return true;
    }

    function onSessionStart() {

    }

    function onRequestEnd(string targetPage) {
    }

    private function checkDatabaseSetup() {
        try {
            queryExecute( "
                select * 
                from orders 
            ", {}, {datasource=application.datasource} );

            return true;
        } catch ( any e ) {
            return false;
        }
    }
}