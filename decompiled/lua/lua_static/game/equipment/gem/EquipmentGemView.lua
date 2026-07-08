--[[ 
    装备宝石：宝石列表界面
    2019.11.14   Awen
 ]]
local EquipmentGemView = class("EquipmentGemView", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemView.create(data)
    local view = EquipmentGemView.new()
    Drequire("game.equipment.gem.EquipmentGemView_ui"):create(view, 1)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function EquipmentGemView:initView(data)
    -- dump(data, 'EquipmentGemView:initView', 10)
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
    
    self:refreshData()

    self.ui.m_btnInlay:setVisible(false)
    if self.v_data.gem then
        local _gemInfo = EquipmentGemController:getGemInfoByUuid(self.v_data.gem.uuid)
        self.ui.m_labelCurDesc:setString(string.format("%s%s(max:%s)", getLang(_gemInfo.effect_dialog),EquipmentGemController:getGemEffectValue(_gemInfo, true)))
        self.ui.m_labelInlay:setString(getLang("52034809"))  --52034809=已镶嵌

        local _icon = CCLoadSprite:createSprite(string.format("%s.png", self.v_data.gem.icon))
        CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, 60)
        self.ui.m_nodeCur:addChild(_icon)

        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnInlay, getLang("221267"))  --221267=更换
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnInlay, getLang("221265"))  --221265=镶嵌
    end
    return true
end

function EquipmentGemView:refreshData()
    local _data = {}
    local _temp = {}
    local _fliterColor = ""
    local _isAll = true
    for i,v in ipairs(self.v_fliterColor or {}) do
        if _isAll and not v then
            _isAll = false
        end
        local _temp = i > 1 and ";" or ""
        _fliterColor = string.format("%s%s%d", _fliterColor, _temp, v and 1 or 0)
    end
    if _isAll then
        _fliterColor = "all"
    end

    local _fliterType = ""
    for i,v in ipairs(self.v_fliterType or {}) do
        local _temp = i > 1 and ";" or ""
        _fliterType = string.format("%s%s%d", _fliterType, _temp, v and 1 or 0)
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
            gem.recommend = true
            table.insert(_tempGems, 1, gem)
        end
    end
    
    for _,v in ipairs(_tempGems or {}) do
        if v.uuid ~= self.v_data.exclude and atoi(v.pos) == 0 then
            if v.type == "2" or (v.type == "1" and (not self.v_subType[v.subtype])) then
                for _,vv in ipairs(string.split(v.site, ";") or {}) do
                    if atoi(vv) == self.v_equipSite then
                        v.extra = {type=self.v_data.type, view=self.ui.m_tableView, noHint=true}
                        table.insert(_temp, v)
                        if #_temp >= 4 then
                            table.insert(_data, _temp)
                            _temp = {}
                        end
                        break
                    end
                end
            end
        end
    end
    table.insert(_data, _temp)
    local _minRow = 6
    if #_data < _minRow then
        for i = #_data, _minRow do
            table.insert(_data, {})
        end
    end

    self.ui:setTableViewDataSource("m_tableView", _data)
end

function EquipmentGemView:refreshFliter()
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

function EquipmentGemView:refreshInlay(cdata)
    if cdata then
        local _uuid = tolua.cast(cdata, "CCString"):getCString()
        if _uuid then
            self.v_gemUuid = _uuid
            self.ui.m_btnInlay:setVisible(true)
            local _gemInfo = EquipmentGemController:getGemInfoByUuid(_uuid)
            self.ui.m_labelDesc:setString(string.format("%s+%s(max:%s)", getLang(_gemInfo.effect_dialog),EquipmentGemController:getGemEffectValue(_gemInfo, true)))

            local _icon = CCLoadSprite:createSprite(string.format("%s.png", _gemInfo.icon))
            CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, 60)
            self.ui.m_nodeNew:removeAllChildren()
            self.ui.m_nodeNew:addChild(_icon)
        end
    end
end

function EquipmentGemView:onEnter()
    registerScriptObserver(self, self.refreshInlay, "EquipmentGemCell:refreshState2")
end

function EquipmentGemView:onExit()
    unregisterScriptObserver(self, "EquipmentGemCell:refreshState2")
end

function EquipmentGemView:onClickBtnGemFilter()
    local _visible = self.ui.m_nodeFilterGem:isVisible()
    self.ui.m_nodeFilterGem:setVisible(not _visible)
    if not _visible then
        self:refreshFliter()
    end
end

function EquipmentGemView:onClickBtnGemColor(index)
    self.v_fliterColor[index] = not self.v_fliterColor[index]
    self:refreshFliter()
end

function EquipmentGemView:onClickBtnGemType(index)
    self.v_fliterType[index] = not self.v_fliterType[index]
    self:refreshFliter()
end

function EquipmentGemView:onClickBtnAllGem()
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

function EquipmentGemView:onClickBtnGemOk()
    self.ui.m_nodeFilterGem:setVisible(false)
    self:refreshData()
end

function EquipmentGemView:onClickBtnInlay()
    require("game.equipment.gem.EquipmentGemCommand").reqInlay(self.v_data.equipUuid, self.v_data.pos, self.v_gemUuid)
end

return EquipmentGemView