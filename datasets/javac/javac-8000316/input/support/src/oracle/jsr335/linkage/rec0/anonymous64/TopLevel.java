/*
 * Copyright (c) 2012, Oracle and/or its affiliates. All rights reserved.
 */
package oracle.jsr335.linkage.rec0.anonymous64;

/**
 * Marker class - end of chain.
 * @author Sergey Kuksenko (sergey.kuksenko@oracle.com)
 */
public class TopLevel implements Level {

    @Override
    public Level up() {
        return null;
    }    

}
