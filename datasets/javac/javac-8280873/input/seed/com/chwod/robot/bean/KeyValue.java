package com.chwod.robot.bean;

import java.io.Serializable;

/**
 * 键值对对象，方便传递和定义
 * 
 * @author liuxun
 *
 */
public class KeyValue<K, V> implements Serializable {

	private static final long serialVersionUID = 8574464244091684743L;

	private Object key;

	private Object value;

	public KeyValue() {
	}

	public KeyValue(K key, V value) {
		this.key = key;
		this.value = value;
	}

	@SuppressWarnings("unchecked")
	public K getKey() {
		if (this.key != null) {
			return (K) this.key;
		}
		return null;
	}

	public KeyValue<K, V> setKey(V key) {
		this.key = key;
		return this;
	}

	@SuppressWarnings("unchecked")
	public V getValue() {
		if (this.value != null) {
			return (V) this.value;
		}
		return null;
	}

	public KeyValue<K, V> setValue(V value) {
		this.value = value;
		return this;
	}
}
