package com.aurelia.jewellery.model;

import java.sql.Timestamp;

public class Area {
    private int id;
    private String areaName;
    private String description;
    private Timestamp createdAt;
    private int customerCount;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getAreaName() { return areaName; }
    public void setAreaName(String areaName) { this.areaName = areaName; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public int getCustomerCount() { return customerCount; }
    public void setCustomerCount(int customerCount) { this.customerCount = customerCount; }
}
