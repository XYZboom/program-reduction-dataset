package main

import "strings"

type MatchLogResult struct {
	Index          int
	BodyBytesSent  string
	Cid            string
	ClassAndMethod string
	Day            string
	File           string
	Host           string
	HttpReferer    string
	HttpUserAgent  string
	Level          string
	Line           string
	Logger         string
	Message        string
	Method         string
	Month          string
	Path           string
	Pid            string
	Process        string
	Protocol       string
	RemoteAddr     string
	RemoteUser     string
	StatusCode     string
	Thread         string
	Tid            string
	Time           string
	Timestamp      string
}

func MatchLog(input string, res *MatchLogResult) bool {
	var regs [20]int
	for i := range regs {
		regs[i] = -1
	}

	pos := 0
	n := len(input)
	var matchRegs [20]int
	matchState := -1
	matchFromRegs := false
	var c byte

	regs[0] = 0

	goto State12

State0:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x39 || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		regs[8] = pos
		pos++
		goto State2
	case c == ':':
		regs[9] = pos
		pos++
		goto State14
	default:
		regs[9] = pos
		pos++
		goto State22
	}

State1:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x22); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x21 || c >= 0x23 && c <= 0xFF:
		pos++
		goto State1
	default:
		regs[19] = pos
		pos++
		// Inlined State178
		matchState = 178
		matchFromRegs = true
		if pos >= n {
			goto End
		}
		goto End
	}

State2:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x39 || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		pos++
		goto State2
	case c == ':':
		regs[9] = pos
		pos++
		goto State14
	default:
		regs[9] = pos
		pos++
		goto State22
	}

State3:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c == ' ':
		regs[15] = pos
		pos++
		goto State49
	case c >= '0' && c <= '9':
		pos++
		goto State3
	default:
		goto End
	}

State4:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0x5C || c >= 0x5E && c <= 0xFF:
		regs[0] = pos
		pos++
		goto State8
	case c == ' ':
		regs[0] = pos
		pos++
		goto State4
	default:
		regs[1] = pos
		pos++
		goto State65
	}

State5:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= '0' && c <= '9':
		pos++
		goto State5
	case c == ']':
		regs[11] = pos
		pos++
		// Inlined State68
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c == ':':
			pos++
			goto State14
		default:
			goto End
		}
	default:
		goto End
	}

State6:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0x5C || c >= 0x5E && c <= 0xFF:
		regs[6] = pos
		pos++
		goto State44
	case c == ' ':
		regs[6] = pos
		pos++
		goto State6
	default:
		regs[7] = pos
		pos++
		goto State25
	}

State7:
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c == '-') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c == ' ') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		regs[2] = pos
		pos++
		goto State37
	default:
		goto End
	}

State8:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x5D); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x5C || c >= 0x5E && c <= 0xFF:
		pos++
		goto State8
	default:
		regs[1] = pos
		pos++
		goto State65
	}

State9:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D || c == ' ':
		pos++
		goto State9
	case c >= '0' && c <= '9':
		regs[2] = pos
		pos++
		// Inlined State125
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D || c == ' ':
			regs[3] = pos
			pos++
			goto State46
		case c >= '0' && c <= '9':
			pos++
			// Inlined State35
			if pos >= n {
				goto End
			}
			c = input[pos]
			switch {
			case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D || c == ' ':
				regs[3] = pos
				pos++
				goto State46
			default:
				goto End
			}
		default:
			goto End
		}
	default:
		goto End
	}

State10:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x28); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x27 || c >= 0x29 && c <= 0xFF:
		pos++
		goto State10
	default:
		regs[1] = pos
		pos++
		goto State35
	}

State11:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x5D); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x5C || c >= 0x5E && c <= 0xFF:
		pos++
		goto State11
	default:
		regs[3] = pos
		pos++
		// Inlined State45
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == ' ') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= '0' && c <= '9':
			regs[4] = pos
			pos++
			goto State26
		default:
			goto End
		}
	}

State12:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D || c == ' ':
		pos++
		goto State13
	case c >= '0' && c <= '9':
		regs[0] = pos
		pos++
		// Inlined State142
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= '0' && c <= '9':
			pos++
			// Inlined State127
			if pos >= n {
				goto End
			}
			c = input[pos]
			switch {
			case c == '.':
				pos++
				goto State33
			case c >= '0' && c <= '9':
				pos++
				// Inlined State6
				if pos >= n {
					goto End
				}
				c = input[pos]
				switch {
				case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D || c == ' ':
					regs[1] = pos
					pos++
					goto State9
				case c == '.':
					pos++
					goto State33
				case c >= '0' && c <= '9':
					pos++
					// Inlined State123
					if pos >= n {
						goto End
					}
					c = input[pos]
					switch {
					case c == '-':
						pos++
						// Inlined State95
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == '-') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == ' ') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == ':') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == ':') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == '.') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == ' ') {
							goto End
						}
						regs[1] = pos
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						switch {
						case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0xFF:
							regs[2] = pos
							pos++
							goto State36
						default:
							goto End
						}
					case c == '/':
						pos++
						// Inlined State96
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == '/') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == ' ') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == ':') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == ':') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c >= '0' && c <= '9') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == ' ') {
							goto End
						}
						regs[1] = pos
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						if !(c == '[') {
							goto End
						}
						pos++
						// Merged State0
						if pos >= n {
							goto End
						}
						c = input[pos]
						switch {
						case c >= 0x00 && c <= 0x5C || c >= 0x5E && c <= 0xFF:
							regs[2] = pos
							pos++
							goto State11
						default:
							goto End
						}
					default:
						goto End
					}
				default:
					goto End
				}
			case c >= 'A' && c <= 'Z' || c == '_' || c >= 'a' && c <= 'z':
				pos++
				goto State39
			default:
				goto End
			}
		case c >= 'A' && c <= 'Z' || c == '_' || c >= 'a' && c <= 'z':
			pos++
			goto State45
		default:
			goto End
		}
	case c >= 'A' && c <= 'Z' || c == '_' || c >= 'b' && c <= 'z':
		regs[0] = pos
		pos++
		// Inlined State143
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= '0' && c <= '9' || c >= 'A' && c <= 'Z' || c == '_' || c >= 'a' && c <= 'z':
			pos++
			goto State45
		default:
			goto End
		}
	case c == '[':
		pos++
		// Inlined State14
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0x5C || c >= 0x5E && c <= 0xFF:
			regs[0] = pos
			pos++
			goto State8
		case c == ' ':
			regs[0] = pos
			pos++
			goto State4
		default:
			goto End
		}
	case c == 'a':
		regs[0] = pos
		pos++
		// Inlined State140
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= '0' && c <= '9' || c >= 'A' && c <= 'Z' || c == '_' || c >= 'a' && c <= 's' || c >= 'u' && c <= 'z':
			pos++
			goto State45
		case c == 't':
			pos++
			// Inlined State58
			if pos >= n {
				goto End
			}
			c = input[pos]
			switch {
			case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D || c == ' ':
				pos++
				goto State17
			case c >= '0' && c <= '9' || c >= 'A' && c <= 'Z' || c == '_' || c >= 'a' && c <= 'z':
				pos++
				goto State39
			default:
				goto End
			}
		default:
			goto End
		}
	default:
		goto End
	}

State13:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D || c == ' ':
		pos++
		goto State13
	case c == 'a':
		pos++
		// Inlined State34
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == 't') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D || c == ' ':
			pos++
			goto State17
		default:
			goto End
		}
	default:
		goto End
	}

State14:
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !((c >= 0x09 && c <= 0x0A) || (c >= 0x0C && c <= 0x0D) || c == ' ') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	default:
		regs[12] = pos
		pos++
		goto State55
	}

State15:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x20); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		pos++
		goto State15
	default:
		regs[9] = pos
		pos++
		// Inlined State155
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x21 || c >= 0x23 && c <= 0xFF:
			regs[10] = pos
			pos++
			goto State20
		default:
			goto End
		}
	}

State16:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x20); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		pos++
		goto State16
	default:
		regs[9] = pos
		pos++
		// Inlined State69
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == ':') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == ' ') {
			goto End
		}
		pos++
		// Merged State0
		matchState = 184
		matchRegs = regs
		matchRegs[10] = pos
		matchRegs[11] = pos
		matchFromRegs = false
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		default:
			regs[10] = pos
			pos++
			goto State64
		}
	}

State17:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= 0x21 && c <= 0x27 || c >= 0x29 && c <= 0xFF:
		regs[0] = pos
		pos++
		goto State10
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D || c == ' ':
		regs[0] = pos
		pos++
		goto State38
	default:
		goto End
	}

State18:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x39 || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		regs[8] = pos
		pos++
		goto State2
	default:
		goto End
	}

State19:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x20); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		pos++
		goto State19
	default:
		regs[7] = pos
		pos++
		// Inlined State130
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0xFF:
			regs[8] = pos
			pos++
			goto State15
		default:
			goto End
		}
	}

State20:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x22); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x21 || c >= 0x23 && c <= 0xFF:
		pos++
		goto State20
	default:
		regs[11] = pos
		pos++
		// Inlined State46
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == ' ') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c >= '0' && c <= '9') {
			goto End
		}
		regs[12] = pos
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c >= '0' && c <= '9') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c >= '0' && c <= '9') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == ' ') {
			goto End
		}
		regs[13] = pos
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c == '-':
			regs[14] = pos
			pos++
			// Inlined State32
			if pos >= n {
				goto End
			}
			c = input[pos]
			switch {
			case c == ' ':
				regs[15] = pos
				pos++
				goto State49
			default:
				goto End
			}
		case c >= '0' && c <= '9':
			regs[14] = pos
			pos++
			goto State3
		default:
			goto End
		}
	}

State21:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '/' || c >= 0x3A && c <= 0xFF:
		pos++
		goto State29
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State41
	case c == ' ':
		regs[7] = pos
		pos++
		goto State18
	default:
		regs[10] = pos
		pos++
		goto State40
	}

State22:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= '0' && c <= '9':
		regs[10] = pos
		pos++
		goto State5
	default:
		goto End
	}

State23:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x22); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x21 || c >= 0x23 && c <= 0xFF:
		pos++
		goto State23
	default:
		regs[17] = pos
		pos++
		goto State24
	}

State24:
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c == ' ') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c == 0x22) {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x21 || c >= 0x23 && c <= 0xFF:
		regs[18] = pos
		pos++
		goto State1
	default:
		goto End
	}

State25:
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c == ' ') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		regs[8] = pos
		pos++
		goto State16
	default:
		goto End
	}

State26:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c == '#':
		regs[5] = pos
		pos++
		// Inlined State10
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= '0' && c <= '9':
			regs[6] = pos
			pos++
			goto State27
		default:
			goto End
		}
	case c >= '0' && c <= '9':
		pos++
		goto State26
	default:
		goto End
	}

State27:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= '0' && c <= '9':
		pos++
		goto State27
	case c == ':':
		regs[7] = pos
		pos++
		// Inlined State11
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == ' ') {
			goto End
		}
		pos++
		// Merged State0
		matchState = 176
		matchRegs = regs
		matchRegs[10] = pos
		matchRegs[11] = pos
		matchFromRegs = false
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x29 || c >= 0x2B && c <= 0xFF:
			regs[10] = pos
			pos++
			goto State66
		default:
			regs[10] = pos
			pos++
			// Inlined State182
			matchState = 182
			matchRegs = regs
			matchRegs[11] = pos
			matchFromRegs = false
			if pos >= n {
				goto End
			}
			c = input[pos]
			switch {
			case c >= 0x00 && c <= 0x2F || c >= 0x3A && c <= 0xFF:
				pos++
				goto State66
			default:
				regs[8] = pos
				pos++
				goto State67
			}
		}
	default:
		goto End
	}

State28:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c == ')':
		regs[5] = pos
		pos++
		// Inlined State156
		matchState = 156
		matchFromRegs = true
		if pos >= n {
			goto End
		}
		goto End
	case c >= '0' && c <= '9':
		pos++
		goto State28
	default:
		goto End
	}

State29:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		pos++
		goto State29
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State41
	default:
		regs[7] = pos
		pos++
		goto State18
	}

State30:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		pos++
		goto State29
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		// Inlined State154
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '9' || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
			regs[8] = pos
			pos++
			goto State57
		case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
			regs[7] = pos
			pos++
			goto State50
		case c == ' ':
			regs[7] = pos
			pos++
			goto State63
		default:
			regs[12] = pos
			pos++
			goto State51
		}
	default:
		regs[7] = pos
		pos++
		// Inlined State55
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x39 || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
			regs[8] = pos
			pos++
			goto State58
		default:
			regs[12] = pos
			pos++
			goto State55
		}
	}

State31:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '9' || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		regs[8] = pos
		pos++
		goto State48
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State31
	case c == ' ':
		regs[7] = pos
		pos++
		goto State0
	case c == ':':
		regs[9] = pos
		pos++
		goto State30
	default:
		regs[9] = pos
		pos++
		goto State21
	}

State32:
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c == ' ':
		regs[1] = pos
		pos++
		goto State7
	case c >= '0' && c <= '9':
		pos++
		// Inlined State115
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c == ' ':
			regs[1] = pos
			pos++
			goto State7
		default:
			goto End
		}
	default:
		goto End
	}

State33:
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c == '.':
		pos++
		goto State34
	case c >= '0' && c <= '9':
		pos++
		// Inlined State61
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c == '.':
			pos++
			goto State34
		default:
			goto End
		}
	default:
		goto End
	}

State34:
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c == '.':
		pos++
		goto State32
	case c >= '0' && c <= '9':
		pos++
		// Inlined State59
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c == '.':
			pos++
			goto State32
		default:
			goto End
		}
	default:
		goto End
	}

State35:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x39 || c >= 0x3B && c <= 0xFF:
		regs[2] = pos
		pos++
		goto State47
	default:
		goto End
	}

State36:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x20); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		pos++
		goto State36
	default:
		regs[3] = pos
		pos++
		// Inlined State147
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= '0' && c <= '9':
			regs[4] = pos
			pos++
			goto State43
		default:
			goto End
		}
	}

State37:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x20); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		pos++
		goto State37
	default:
		regs[3] = pos
		pos++
		// Inlined State52
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == '[') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x5C || c >= 0x5E && c <= 0xFF:
			regs[4] = pos
			pos++
			goto State42
		default:
			goto End
		}
	}

State38:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= 0x21 && c <= 0x27 || c >= 0x29 && c <= 0xFF:
		regs[0] = pos
		pos++
		goto State10
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D || c == ' ':
		regs[0] = pos
		pos++
		goto State38
	default:
		regs[1] = pos
		pos++
		goto State35
	}

State39:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D || c == ' ':
		regs[1] = pos
		pos++
		goto State9
	default:
		goto End
	}

State40:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '/' || c >= 0x3A && c <= 0x5C || c >= 0x5E && c <= 0xFF:
		pos++
		goto State29
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State41
	case c == ' ':
		regs[7] = pos
		pos++
		goto State18
	case c >= '0' && c <= '9':
		pos++
		goto State40
	default:
		regs[11] = pos
		pos++
		// Inlined State74
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '9' || c >= 0x3B && c <= 0xFF:
			pos++
			goto State29
		case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
			regs[7] = pos
			pos++
			goto State41
		case c == ' ':
			regs[7] = pos
			pos++
			goto State18
		default:
			pos++
			goto State30
		}
	}

State41:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '9' || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		regs[8] = pos
		pos++
		goto State48
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State31
	case c == ' ':
		regs[7] = pos
		pos++
		goto State0
	default:
		pos++
		goto State29
	}

State42:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x5D); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x5C || c >= 0x5E && c <= 0xFF:
		pos++
		goto State42
	default:
		regs[5] = pos
		pos++
		// Inlined State43
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == ' ') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == 0x22) {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0xFF:
			regs[6] = pos
			pos++
			goto State19
		default:
			goto End
		}
	}

State43:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c == ' ':
		regs[5] = pos
		pos++
		// Inlined State18
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == '-') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == '-') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == '-') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == ' ') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		if !(c == '[') {
			goto End
		}
		pos++
		// Merged State0
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0x5C || c >= 0x5E && c <= 0xFF:
			regs[6] = pos
			pos++
			goto State44
		case c == ' ':
			regs[6] = pos
			pos++
			goto State6
		default:
			goto End
		}
	case c >= '0' && c <= '9':
		pos++
		goto State43
	default:
		goto End
	}

State44:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x5D); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x5C || c >= 0x5E && c <= 0xFF:
		pos++
		goto State44
	default:
		regs[7] = pos
		pos++
		goto State25
	}

State45:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= '0' && c <= '9' || c >= 'A' && c <= 'Z' || c == '_' || c >= 'a' && c <= 'z':
		pos++
		goto State39
	default:
		goto End
	}

State46:
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	regs[4] = pos
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c == ':') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c == ':') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c >= '0' && c <= '9') {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !((c >= 0x09 && c <= 0x0A) || (c >= 0x0C && c <= 0x0D) || c == ' ') {
		goto End
	}
	regs[5] = pos
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		regs[6] = pos
		pos++
		goto State29
	default:
		goto End
	}

State47:
	if pos >= n {
		goto End
	}
	if idx := strings.IndexByte(input[pos:], 0x3A); idx >= 0 {
		pos += idx
	} else {
		pos = n
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x39 || c >= 0x3B && c <= 0xFF:
		pos++
		goto State47
	default:
		regs[3] = pos
		pos++
		// Inlined State145
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= '0' && c <= '9':
			regs[4] = pos
			pos++
			goto State28
		default:
			goto End
		}
	}

State48:
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '9' || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		pos++
		goto State48
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State31
	case c == ' ':
		regs[7] = pos
		pos++
		goto State0
	case c == ':':
		regs[9] = pos
		pos++
		goto State30
	default:
		regs[9] = pos
		pos++
		goto State21
	}

State49:
	if pos >= n {
		goto End
	}
	c = input[pos]
	if !(c == 0x22) {
		goto End
	}
	pos++
	// Merged State0
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x21 || c >= 0x23 && c <= 0xFF:
		regs[16] = pos
		pos++
		goto State23
	default:
		regs[16] = pos
		regs[17] = pos
		pos++
		goto State24
	}

State50:
	matchState = 159
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '9' || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		regs[8] = pos
		pos++
		goto State57
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State50
	case c == ' ':
		regs[7] = pos
		pos++
		goto State63
	case c == ':':
		regs[9] = pos
		pos++
		goto State52
	default:
		regs[9] = pos
		pos++
		goto State59
	}

State51:
	matchState = 160
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		pos++
		goto State51
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State60
	default:
		regs[7] = pos
		pos++
		goto State61
	}

State52:
	matchState = 162
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		pos++
		goto State51
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		// Inlined State157
		matchState = 157
		matchRegs = regs
		matchRegs[13] = pos
		matchFromRegs = false
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '9' || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
			regs[8] = pos
			pos++
			goto State57
		case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
			regs[7] = pos
			pos++
			goto State50
		case c == ' ':
			regs[7] = pos
			pos++
			goto State63
		default:
			regs[12] = pos
			pos++
			goto State51
		}
	default:
		regs[7] = pos
		pos++
		// Inlined State173
		matchState = 173
		matchRegs = regs
		matchRegs[13] = pos
		matchFromRegs = false
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x39 || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
			regs[8] = pos
			pos++
			goto State58
		default:
			regs[12] = pos
			pos++
			goto State55
		}
	}

State53:
	matchState = 163
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x2F || c >= 0x3A && c <= 0xFF:
		pos++
		goto State55
	default:
		regs[10] = pos
		pos++
		goto State62
	}

State54:
	matchState = 164
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '/' || c >= 0x3A && c <= 0x5C || c >= 0x5E && c <= 0xFF:
		pos++
		goto State51
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State60
	case c == ' ':
		regs[7] = pos
		pos++
		goto State61
	case c >= '0' && c <= '9':
		pos++
		goto State54
	default:
		regs[11] = pos
		pos++
		// Inlined State161
		matchState = 161
		matchRegs = regs
		matchRegs[13] = pos
		matchFromRegs = false
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '9' || c >= 0x3B && c <= 0xFF:
			pos++
			goto State51
		case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
			regs[7] = pos
			pos++
			goto State60
		case c == ' ':
			regs[7] = pos
			pos++
			goto State61
		default:
			pos++
			goto State52
		}
	}

State55:
	matchState = 165
	regs[13] = pos
	matchFromRegs = true
	if pos >= n {
		goto End
	}
	pos = n
	goto State55

State56:
	matchState = 167
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= 0x21 && c <= 0xFF:
		pos++
		goto State55
	default:
		pos++
		// Inlined State158
		matchState = 158
		matchRegs = regs
		matchRegs[13] = pos
		matchFromRegs = false
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		default:
			regs[12] = pos
			pos++
			goto State55
		}
	}

State57:
	matchState = 168
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '9' || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		pos++
		goto State57
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State50
	case c == ' ':
		regs[7] = pos
		pos++
		goto State63
	case c == ':':
		regs[9] = pos
		pos++
		goto State52
	default:
		regs[9] = pos
		pos++
		goto State59
	}

State58:
	matchState = 169
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x39 || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		pos++
		goto State58
	case c == ':':
		regs[9] = pos
		pos++
		goto State56
	default:
		regs[9] = pos
		pos++
		goto State53
	}

State59:
	matchState = 170
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '/' || c >= 0x3A && c <= 0xFF:
		pos++
		goto State51
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State60
	case c == ' ':
		regs[7] = pos
		pos++
		goto State61
	default:
		regs[10] = pos
		pos++
		goto State54
	}

State60:
	matchState = 171
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x08 || c == 0x0B || c >= 0x0E && c <= 0x1F || c >= '!' && c <= '9' || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		regs[8] = pos
		pos++
		goto State57
	case c >= 0x09 && c <= 0x0A || c >= 0x0C && c <= 0x0D:
		regs[7] = pos
		pos++
		goto State50
	case c == ' ':
		regs[7] = pos
		pos++
		goto State63
	default:
		pos++
		goto State51
	}

State61:
	matchState = 172
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x39 || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		regs[8] = pos
		pos++
		goto State58
	default:
		pos++
		goto State55
	}

State62:
	matchState = 174
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x2F || c >= 0x3A && c <= 0x5C || c >= 0x5E && c <= 0xFF:
		pos++
		goto State55
	case c >= '0' && c <= '9':
		pos++
		goto State62
	default:
		regs[11] = pos
		pos++
		// Inlined State166
		matchState = 166
		matchRegs = regs
		matchRegs[13] = pos
		matchFromRegs = false
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		case c >= 0x00 && c <= 0x39 || c >= 0x3B && c <= 0xFF:
			pos++
			goto State55
		default:
			pos++
			goto State56
		}
	}

State63:
	matchState = 175
	matchRegs = regs
	matchRegs[13] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x39 || c >= ';' && c <= 'Z' || c >= 0x5C && c <= 0xFF:
		regs[8] = pos
		pos++
		goto State58
	case c == ':':
		regs[9] = pos
		pos++
		goto State56
	default:
		regs[9] = pos
		pos++
		goto State53
	}

State64:
	matchState = 179
	regs[11] = pos
	matchFromRegs = true
	if pos >= n {
		goto End
	}
	pos = n
	goto State64

State65:
	matchState = 180
	matchFromRegs = true
	if pos >= n {
		goto End
	}
	goto End

State66:
	matchState = 181
	regs[11] = pos
	matchFromRegs = true
	if pos >= n {
		goto End
	}
	pos = n
	goto State66

State67:
	matchState = 183
	matchRegs = regs
	matchRegs[11] = pos
	matchFromRegs = false
	if pos >= n {
		goto End
	}
	c = input[pos]
	switch {
	case c >= 0x00 && c <= 0x1F || c >= '!' && c <= '/' || c >= 0x3A && c <= 0xFF:
		pos++
		goto State66
	case c == ' ':
		regs[9] = pos
		pos++
		// Inlined State177
		matchState = 177
		matchRegs = regs
		matchRegs[10] = pos
		matchRegs[11] = pos
		matchFromRegs = false
		if pos >= n {
			goto End
		}
		c = input[pos]
		switch {
		default:
			regs[10] = pos
			pos++
			goto State66
		}
	default:
		pos++
		goto State67
	}

End:
	if matchState != -1 {
		switch matchState {
		case 178:
			res.Index = 0
			var s, e int
			if matchFromRegs {
				s, e = regs[0], regs[1]
				if s != -1 && e != -1 && s <= e {
					res.RemoteAddr = input[s:e]
				}
				s, e = regs[2], regs[3]
				if s != -1 && e != -1 && s <= e {
					res.RemoteUser = input[s:e]
				}
				s, e = regs[4], regs[5]
				if s != -1 && e != -1 && s <= e {
					res.Timestamp = input[s:e]
				}
				s, e = regs[6], regs[7]
				if s != -1 && e != -1 && s <= e {
					res.Method = input[s:e]
				}
				s, e = regs[8], regs[9]
				if s != -1 && e != -1 && s <= e {
					res.Path = input[s:e]
				}
				s, e = regs[10], regs[11]
				if s != -1 && e != -1 && s <= e {
					res.Protocol = input[s:e]
				}
				s, e = regs[12], regs[13]
				if s != -1 && e != -1 && s <= e {
					res.StatusCode = input[s:e]
				}
				s, e = regs[14], regs[15]
				if s != -1 && e != -1 && s <= e {
					res.BodyBytesSent = input[s:e]
				}
				s, e = regs[16], regs[17]
				if s != -1 && e != -1 && s <= e {
					res.HttpReferer = input[s:e]
				}
				s, e = regs[18], regs[19]
				if s != -1 && e != -1 && s <= e {
					res.HttpUserAgent = input[s:e]
				}
			} else {
				s, e = matchRegs[0], matchRegs[1]
				if s != -1 && e != -1 && s <= e {
					res.RemoteAddr = input[s:e]
				}
				s, e = matchRegs[2], matchRegs[3]
				if s != -1 && e != -1 && s <= e {
					res.RemoteUser = input[s:e]
				}
				s, e = matchRegs[4], matchRegs[5]
				if s != -1 && e != -1 && s <= e {
					res.Timestamp = input[s:e]
				}
				s, e = matchRegs[6], matchRegs[7]
				if s != -1 && e != -1 && s <= e {
					res.Method = input[s:e]
				}
				s, e = matchRegs[8], matchRegs[9]
				if s != -1 && e != -1 && s <= e {
					res.Path = input[s:e]
				}
				s, e = matchRegs[10], matchRegs[11]
				if s != -1 && e != -1 && s <= e {
					res.Protocol = input[s:e]
				}
				s, e = matchRegs[12], matchRegs[13]
				if s != -1 && e != -1 && s <= e {
					res.StatusCode = input[s:e]
				}
				s, e = matchRegs[14], matchRegs[15]
				if s != -1 && e != -1 && s <= e {
					res.BodyBytesSent = input[s:e]
				}
				s, e = matchRegs[16], matchRegs[17]
				if s != -1 && e != -1 && s <= e {
					res.HttpReferer = input[s:e]
				}
				s, e = matchRegs[18], matchRegs[19]
				if s != -1 && e != -1 && s <= e {
					res.HttpUserAgent = input[s:e]
				}
			}
		case 156:
			res.Index = 1
			var s, e int
			if matchFromRegs {
				s, e = regs[0], regs[1]
				if s != -1 && e != -1 && s <= e {
					res.ClassAndMethod = input[s:e]
				}
				s, e = regs[2], regs[3]
				if s != -1 && e != -1 && s <= e {
					res.File = input[s:e]
				}
				s, e = regs[4], regs[5]
				if s != -1 && e != -1 && s <= e {
					res.Line = input[s:e]
				}
			} else {
				s, e = matchRegs[0], matchRegs[1]
				if s != -1 && e != -1 && s <= e {
					res.ClassAndMethod = input[s:e]
				}
				s, e = matchRegs[2], matchRegs[3]
				if s != -1 && e != -1 && s <= e {
					res.File = input[s:e]
				}
				s, e = matchRegs[4], matchRegs[5]
				if s != -1 && e != -1 && s <= e {
					res.Line = input[s:e]
				}
			}
		case 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175:
			res.Index = 2
			var s, e int
			if matchFromRegs {
				s, e = regs[0], regs[1]
				if s != -1 && e != -1 && s <= e {
					res.Month = input[s:e]
				}
				s, e = regs[2], regs[3]
				if s != -1 && e != -1 && s <= e {
					res.Day = input[s:e]
				}
				s, e = regs[4], regs[5]
				if s != -1 && e != -1 && s <= e {
					res.Time = input[s:e]
				}
				s, e = regs[6], regs[7]
				if s != -1 && e != -1 && s <= e {
					res.Host = input[s:e]
				}
				s, e = regs[8], regs[9]
				if s != -1 && e != -1 && s <= e {
					res.Process = input[s:e]
				}
				s, e = regs[10], regs[11]
				if s != -1 && e != -1 && s <= e {
					res.Pid = input[s:e]
				}
				s, e = regs[12], regs[13]
				if s != -1 && e != -1 && s <= e {
					res.Message = input[s:e]
				}
			} else {
				s, e = matchRegs[0], matchRegs[1]
				if s != -1 && e != -1 && s <= e {
					res.Month = input[s:e]
				}
				s, e = matchRegs[2], matchRegs[3]
				if s != -1 && e != -1 && s <= e {
					res.Day = input[s:e]
				}
				s, e = matchRegs[4], matchRegs[5]
				if s != -1 && e != -1 && s <= e {
					res.Time = input[s:e]
				}
				s, e = matchRegs[6], matchRegs[7]
				if s != -1 && e != -1 && s <= e {
					res.Host = input[s:e]
				}
				s, e = matchRegs[8], matchRegs[9]
				if s != -1 && e != -1 && s <= e {
					res.Process = input[s:e]
				}
				s, e = matchRegs[10], matchRegs[11]
				if s != -1 && e != -1 && s <= e {
					res.Pid = input[s:e]
				}
				s, e = matchRegs[12], matchRegs[13]
				if s != -1 && e != -1 && s <= e {
					res.Message = input[s:e]
				}
			}
		case 176, 177, 181, 182, 183:
			res.Index = 3
			var s, e int
			if matchFromRegs {
				s, e = regs[0], regs[1]
				if s != -1 && e != -1 && s <= e {
					res.Timestamp = input[s:e]
				}
				s, e = regs[2], regs[3]
				if s != -1 && e != -1 && s <= e {
					res.Level = input[s:e]
				}
				s, e = regs[4], regs[5]
				if s != -1 && e != -1 && s <= e {
					res.Pid = input[s:e]
				}
				s, e = regs[6], regs[7]
				if s != -1 && e != -1 && s <= e {
					res.Tid = input[s:e]
				}
				s, e = regs[8], regs[9]
				if s != -1 && e != -1 && s <= e {
					res.Cid = input[s:e]
				}
				s, e = regs[10], regs[11]
				if s != -1 && e != -1 && s <= e {
					res.Message = input[s:e]
				}
			} else {
				s, e = matchRegs[0], matchRegs[1]
				if s != -1 && e != -1 && s <= e {
					res.Timestamp = input[s:e]
				}
				s, e = matchRegs[2], matchRegs[3]
				if s != -1 && e != -1 && s <= e {
					res.Level = input[s:e]
				}
				s, e = matchRegs[4], matchRegs[5]
				if s != -1 && e != -1 && s <= e {
					res.Pid = input[s:e]
				}
				s, e = matchRegs[6], matchRegs[7]
				if s != -1 && e != -1 && s <= e {
					res.Tid = input[s:e]
				}
				s, e = matchRegs[8], matchRegs[9]
				if s != -1 && e != -1 && s <= e {
					res.Cid = input[s:e]
				}
				s, e = matchRegs[10], matchRegs[11]
				if s != -1 && e != -1 && s <= e {
					res.Message = input[s:e]
				}
			}
		case 179, 184:
			res.Index = 4
			var s, e int
			if matchFromRegs {
				s, e = regs[0], regs[1]
				if s != -1 && e != -1 && s <= e {
					res.Timestamp = input[s:e]
				}
				s, e = regs[2], regs[3]
				if s != -1 && e != -1 && s <= e {
					res.Level = input[s:e]
				}
				s, e = regs[4], regs[5]
				if s != -1 && e != -1 && s <= e {
					res.Pid = input[s:e]
				}
				s, e = regs[6], regs[7]
				if s != -1 && e != -1 && s <= e {
					res.Thread = input[s:e]
				}
				s, e = regs[8], regs[9]
				if s != -1 && e != -1 && s <= e {
					res.Logger = input[s:e]
				}
				s, e = regs[10], regs[11]
				if s != -1 && e != -1 && s <= e {
					res.Message = input[s:e]
				}
			} else {
				s, e = matchRegs[0], matchRegs[1]
				if s != -1 && e != -1 && s <= e {
					res.Timestamp = input[s:e]
				}
				s, e = matchRegs[2], matchRegs[3]
				if s != -1 && e != -1 && s <= e {
					res.Level = input[s:e]
				}
				s, e = matchRegs[4], matchRegs[5]
				if s != -1 && e != -1 && s <= e {
					res.Pid = input[s:e]
				}
				s, e = matchRegs[6], matchRegs[7]
				if s != -1 && e != -1 && s <= e {
					res.Thread = input[s:e]
				}
				s, e = matchRegs[8], matchRegs[9]
				if s != -1 && e != -1 && s <= e {
					res.Logger = input[s:e]
				}
				s, e = matchRegs[10], matchRegs[11]
				if s != -1 && e != -1 && s <= e {
					res.Message = input[s:e]
				}
			}
		case 180:
			res.Index = 5
			var s, e int
			if matchFromRegs {
				s, e = regs[0], regs[1]
				if s != -1 && e != -1 && s <= e {
					res.Thread = input[s:e]
				}
			} else {
				s, e = matchRegs[0], matchRegs[1]
				if s != -1 && e != -1 && s <= e {
					res.Thread = input[s:e]
				}
			}
		}
		return true
	}
	return false
}
