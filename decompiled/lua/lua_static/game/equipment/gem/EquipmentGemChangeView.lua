--[[ 
    装备宝石：宝石列表界面
    2021.1.18   Awen
 ]]
local EquipmentGemChangeView = class("EquipmentGemChangeView", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemChangeView.create(data)
    local view = EquipmentGemChangeView.new()
    Drequire("game.equipment.gem.EquipmentGemChangeView_ui"):create(view, 0)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function EquipmentGemChangeView:initView(data)
    -- dump(data, 'EquipmentGemChangeView:initView', 10)
    self.v_data = data
    self.ui.m_nodeFilterGem:setVisible(false)

    self.v_equipSite = nil
    self.v_subType = {}
    if data.equipUuid then
        local eInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", data.equipUuid)
        if eInfo then
            self.v_equipSite = eInfo:call("getSite")
            local _gems = eInfo:call("getGems")
            for i,v in ipairs(string.split(_gems, ";") or {}) do
                local _gemInfo = EquipmentGemController:getGemInfoByUuid(v)
                if _gemInfo and _gemInfo.type == "1" and atoi(_gemInfo.pos) ~= atoi(self.v_data.pos) then
                    self.v_subType[_gemInfo.subtype] = true
                end
            end
        end
    end

    self.v_fliterColor = {true, true, true, true, true}
    self.v_fliterType = {true, true}
    for i,v in ipairs(self.v_fliterColor or {}) do
        self["onClickBtnGemColor"..i] = function()
            self:onClickBtnGemColor(i)
        end
    end
    for i,v in ipairs(self.v_fliterType or {}) do
        self["onClickBtnGemType"..i] = function()
            self:onClickBtnGemType(i)
        end
    end
    
    if self.v_data.gem then
        self.isInlay = true
        local _gemInfo = EquipmentGemController:getGemInfoByUuid(self.v_data.gem.uuid)
        EquipmentGemController:addGemIcon(_gemInfo, self.ui.m_nodeGem, self.ui.m_labelCurName, self.ui.m_labelCurLevel, true)
        self.ui.m_labelCurEffect:setString(string.format("%s%s(max:%s)", getLang(_gemInfo.effect_dialog),EquipmentGemController:getGemEffectValue(_gemInfo, true)))
        self.ui.m_labelEmpty:setVisible(false)
    else
        self.isInlay = false
        self.ui.m_bgGem:setVisible(false)
        self.ui.m_labelEmpty:setVisible(true)
    end

    self:refreshData()
    return true
end

function EquipmentGemChangeView:refreshData()
    local _fliterColor = ""
    local _isAll = true
    for i,v in ipairs(self.v_fliterColor or {}) do
        if _isAll and not v then
            _isAll = false
        end
        local _t = i > 1 and ";" or ""
        _fliterColor = string.format("%s%s%d", _fliterColor, _t, v and 1 or 0)
    end
    if _isAll then
        _fliterColor = "all"
    end

    local _fliterType = ""
    for i,v in ipairs(self.v_fliterType or {}) do
        local _t = i > 1 and ";" or ""
        _fliterType = string.format("%s%s%d", _fliterType, _t, v and 1 or 0)
    end
    local _tempGems = EquipmentGemController:getAllGems(_fliterColor, _fliterType)
    table.sort(_tempGems, function(a, b)
        local aLevel = atoi(a.level)
        local bLevel = atoi(b.level)
        if aLevel ~= bLevel then
            return aLevel > bLevel
        else
            local aColor = atoi(a.color)
            local bColor = atoi(b.color)
            if aColor ~= bColor then
                return aColor > bColor
            else
                local aSubtype = atoi(a.subtype)
                local bSubtype = atoi(b.subtype)
                if aSubtype ~= bSubtype then
                    return aSubtype < bSubtype
                else
                    return atoi(a.exp) > atoi(b.exp)
                end
            end
        end
    end)

    if self.v_data.better and self.v_data.gem then
        local _queue = {}
        local _tempCnt = #_tempGems
        for index = _tempCnt, 1, -1 do
            local gem = _tempGems[index]
            if atoi(gem.pos) == 0 
                and gem.effect == self.v_data.gem.effect 
                and gem.color > self.v_data.gem.color then

                local gem = table.remove(_tempGems, index)
                table.insert(_queue, gem)
            end
        end

        for _, gem in ipairs(_queue) do
            gem.extra = {recommend = true}
            table.insert(_tempGems, 1, gem)
        end
    end
    
    local _temp = {}
    for _,v in ipairs(_tempGems or {}) do
        if v.uuid ~= self.v_data.exclude and atoi(v.pos) == 0 then
            if v.type == "2" or (v.type == "1" and (not self.v_subType[v.subtype])) then
                for _,vv in ipairs(string.split(v.site, ";") or {}) do
                    if atoi(vv) == self.v_equipSite then
                        if v.extra then
                            v.extra.equipUuid = self.v_data.equipUuid
                            v.extra.pos = self.v_data.pos
                            v.extra.isInlay = self.isInlay
                        else
                            v.extra = {equipUuid=self.v_data.equipUuid, pos=self.v_data.pos, isInlay=self.isInlay}
                        end
                        table.insert(_temp, v)
                        break
                    end
                end
            end
        end
    end
    if not isFunOpenByKey("gem_hide_features") then
        --怀旧服gem_hide_features开启没有挖掘不显示
        table.insert(_temp, {})
    end
   

    self.ui:setTableViewDataSource("m_tableView", _temp)
end

function EquipmentGemChangeView:refreshFliter()
    local _isAll = true
    for i,v in ipairs(self.v_fliterColor or {}) do
        self.ui["m_gemSelectColor" .. i]:setVisible(v)
        if _isAll and not v then
            _isAll = false
        end
    end
    for i,v in ipairs(self.v_fliterType or {}) do
        self.ui["m_gemSelectType" .. i]:setVisible(v)
        if _isAll and not v then
            _isAll = false
        end
    end
    self.ui.m_gemSelectAll:setVisible(_isAll)
end

function EquipmentGemChangeView:onEnter()
    self:setTitleName(getLang("221261"))--221261=宝石
end

function EquipmentGemChangeView:onExit()
end

function EquipmentGemChangeView:onClickBtnGemFilter()
    local _visible = self.ui.m_nodeFilterGem:isVisible()
    self.ui.m_nodeFilterGem:setVisible(not _visible)
    if not _visible then
        self:refreshFliter()
    end
end

function EquipmentGemChangeView:onClickBtnGemColor(index)
    self.v_fliterColor[index] = not self.v_fliterColor[index]
    self:refreshFliter()
end

function EquipmentGemChangeView:onClickBtnGemType(index)
    self.v_fliterType[index] = not self.v_fliterType[index]
    self:refreshFliter()
end

function EquipmentGemChangeView:onClickBtnAllGem()
    local _visible = not self.ui.m_gemSelectAll:isVisible()
    self.ui.m_gemSelectAll:setVisible(_visible)
    for i,v in ipairs(self.v_fliterColor or {}) do
        self.v_fliterColor[i] = _visible
        self.ui["m_gemSelectColor" .. i]:setVisible(_visible)
    end
    for i,v in ipairs(self.v_fliterType or {}) do
        self.v_fliterType[i] = _visible
        self.ui["m_gemSelectType" .. i]:setVisible(_visible)
    end
end

function EquipmentGemChangeView:onClickBtnGemOk()
    self.ui.m_nodeFilterGem:setVisible(false)
    self:refreshData()
end

return EquipmentGemChangeView