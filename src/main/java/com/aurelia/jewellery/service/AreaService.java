package com.aurelia.jewellery.service;

import com.aurelia.jewellery.dao.AreaDAO;
import com.aurelia.jewellery.model.Area;
import com.aurelia.jewellery.model.AreaAnalytics;
import com.aurelia.jewellery.util.ValidationUtil;

import java.sql.SQLException;
import java.util.List;

public class AreaService {

    private final AreaDAO areaDAO = new AreaDAO();

    public List<Area> getAllAreas() throws SQLException {
        return areaDAO.findAll();
    }

    public List<AreaAnalytics> getAreaAnalytics() throws SQLException {
        return areaDAO.getAreaAnalytics();
    }

    public Area getAreaById(int id) throws SQLException {
        return areaDAO.findById(id);
    }

    public void createArea(String areaName, String description) throws SQLException {
        String cleanName = ValidationUtil.requireNonBlank(areaName, "Area Name");
        if (areaDAO.existsByName(cleanName, null)) {
            throw new IllegalArgumentException("An area with the name '" + cleanName + "' already exists.");
        }
        Area area = new Area();
        area.setAreaName(cleanName);
        area.setDescription(ValidationUtil.trimOrEmpty(description));
        areaDAO.insert(area);
    }

    public void updateArea(int id, String areaName, String description) throws SQLException {
        String cleanName = ValidationUtil.requireNonBlank(areaName, "Area Name");
        if (areaDAO.findById(id) == null) {
            throw new IllegalArgumentException("Area not found.");
        }
        if (areaDAO.existsByName(cleanName, id)) {
            throw new IllegalArgumentException("Another area with the name '" + cleanName + "' already exists.");
        }
        Area area = new Area();
        area.setId(id);
        area.setAreaName(cleanName);
        area.setDescription(ValidationUtil.trimOrEmpty(description));
        areaDAO.update(area);
    }

    public void deleteArea(int id) throws SQLException {
        if (areaDAO.findById(id) == null) {
            throw new IllegalArgumentException("Area not found.");
        }
        if (areaDAO.countCustomersByArea(id) > 0) {
            throw new IllegalArgumentException("Cannot delete this area because customers are currently assigned to it.");
        }
        areaDAO.delete(id);
    }
}
