package main

import "fmt"

// ---- plain-Go analogs of the Kubernetes types (no external deps) ----

type myTime struct { // mimics time.Time inside metav1.Time
	wall uint64
	ext  int64
	loc  *int
}

// ObjectMeta mimics k8s.io/apimachinery metav1.ObjectMeta field-for-field
type ObjectMeta struct {
	Name, GenerateName, Namespace, SelfLink, UID, ResourceVersion string
	Generation                 int64
	CreationTimestamp          myTime
	DeletionTimestamp          *myTime
	DeletionGracePeriodSeconds *int64
	Labels                     map[string]string
	Annotations                map[string]string
	OwnerReferences            []int
	Finalizers                 []string
	ManagedFields              []int
}

// RawExtension mimics runtime.RawExtension; first field is a []byte slice
type RawExtension struct {
	Raw    []byte
	Object interface{}
}

// CR mimics apps.ControllerRevision: big struct, then RawExtension, then int64
type CR struct {
	ObjectMeta ObjectMeta
	Data       RawExtension
	Revision   int64
}

func main() {
	raw := RawExtension{Raw: []byte("0123456789")} // length 10

	// Two back-to-back composite literals, BOTH initialized from the same `raw`.
	a := CR{ObjectMeta: ObjectMeta{Name: "n", Namespace: "ns", ResourceVersion: "1"}, Data: raw, Revision: 0}
	b := CR{ObjectMeta: ObjectMeta{Name: "n", Namespace: "ns", ResourceVersion: "1"}, Data: raw, Revision: 1}

	fmt.Printf("a.Data.Raw = %q  (len %d)\n", a.Data.Raw, len(a.Data.Raw))
	fmt.Printf("b.Data.Raw = %q  (len %d)\n", b.Data.Raw, len(b.Data.Raw))

	if len(a.Data.Raw) == 10 && len(b.Data.Raw) == 10 {
		fmt.Println("RESULT: OK  - both slices intact (correct codegen)")
	} else {
		fmt.Println("RESULT: BUG - a slice was corrupted by the compiler (miscompile)")
	}
}
