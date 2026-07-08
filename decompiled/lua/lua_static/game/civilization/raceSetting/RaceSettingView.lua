local cellWidth = 80
local cellDeltaWidth = 80
RaceSettingView = class("RaceSettingView", function() return PopupBaseView:call("create") end)
RaceSettingView.__index = RaceSettingView

-- cell类型
CivilCellState = 
{
    Feature = 1, -- 特性
    Hero = 2, -- 英雄
    Dragon = 3, -- 龙
}

local buttonTextPosY = 14

---------------------------信息 Start ---------------------------
RaceSettingCmd = class("RaceSettingCmd", LuaCommandBase)
function RaceSettingCmd.create(raceType)
    local ret = RaceSettingCmd.new()
    ret:initWithName("civilization.change")
    ret:putParam("civilization_type", CCInteger:create(raceType))
    return ret
end

function RaceSettingCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("Race_Setting_Refresh",params)
    return true
end
--------------------------- 信息 End ---------------------------

function RaceSettingView:create(showType, sel_type)
    local ret = RaceSettingView.new()
    Drequire("game.civilization.raceSetting.RaceSettingView_ui"):create(ret, 1)
    if ret:initView(showType, sel_type) == false then
      return nil
    end
    return ret
end

function RaceSettingView:initView(showType, sel_type)
    self.m_showType = showType or 0
    -- CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    -- CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    -- if DynamicResourceController2:call("checkDynamicResource", "newHero") == false or CCCommonUtilsForLua:call("isTmpZipFileExist", "newHero") then
    --     LuaController:flyHint("", "", getLang(169633))
    --     return
    -- end
    -- if DynamicResourceController2:call("checkDynamicResource", "dragonCave") == false or CCCommonUtilsForLua:call("isTmpZipFileExist", "dragonCave") then
    --     LuaController:flyHint("", "", getLang(169633))
    --     return
    -- end

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)

    self.m_xmlData = CCCommonUtilsForLua:getGroupByKey("civilization")
    if not self.m_xmlData then
        MyPrint("RaceSettingView m_xmlData error !")
        return false
    end
    self.m_typeNum = 0
    for k,v in pairs(self.m_xmlData) do  
        self.m_typeNum = self.m_typeNum + 1  
    end  
    if self.m_typeNum < 1 then
        MyPrint("RaceSettingView m_xmlData error !")
        return
    end
    self.m_nowType = sel_type or 1
    self.m_nowData = {}
    self.m_data = {}
    for k, v in pairs(self.m_xmlData) do
        self.m_data[#self.m_data + 1] = v
    end
    table.sort(self.m_data, function(a, b)
            return tonumber(a.type) < tonumber(b.type)
        end)

    if self.m_nowType > #self.m_data then
        self.m_nowType = #self.m_data
    end

    self.m_nowData = self.m_data[self.m_nowType]
    if not self.m_nowData then
        MyPrint("RaceSettingView m_xmlData first data error !")
        return false
    end
    self.ui.m_selectLabel:setString(getLang("190055"))
    -- local changeCost = CivilizationController:getCivilizationScore()
    -- print("cjy changeCost " ,  changeCost)

    local midSize = self.ui.m_middleNode:getContentSize()
    local partileNode = cc.Node:create()
    self.ui.m_middleNode:addChild(partileNode)
    partileNode:setPosition(cc.p(midSize.width*0.5, midSize.height*0.5))
    self.m_partileNode = partileNode
    self:refreshUI()
    return true;
end

function RaceSettingView:refreshUI(  )
    if self.m_nowData then
        if self.m_nowData.type then
             -- 背景图
            local sprName = "big_bg_mid.png"
            if tonumber(self.m_nowData.type) == 1 then
                self.ui.m_vikNode2:setVisible(false)
                self.ui.m_midNode:setVisible(true)
                self.ui.m_vikNode1:setVisible(false)
                self.ui.m_jpNode:setVisible(false)
                sprName = "big_bg_mid.png"
            elseif tonumber(self.m_nowData.type) == 2 then
                self.ui.m_vikNode2:setVisible(true)
                self.ui.m_midNode:setVisible(false)
                self.ui.m_vikNode1:setVisible(true)
                self.ui.m_jpNode:setVisible(false)
                sprName = "big_bg_vik.png"
            elseif tonumber(self.m_nowData.type) == 3 then
                self.ui.m_vikNode2:setVisible(false)
                self.ui.m_midNode:setVisible(false)
                self.ui.m_vikNode1:setVisible(false)
                self.ui.m_jpNode:setVisible(true)
                sprName = "big_bg_jp.png"
            end
             if self.m_showType == 0 then
                self.ui.m_bgNode:setVisible(false)
                self.ui.m_closeButton:setVisible(true)
            else
                self.ui.m_closeButton:setVisible(false)
                self.ui.m_bgNode:setVisible(true)
                self.ui.m_bgNode:removeAllChildren()
                if DynamicResourceController2:call("checkDynamicResource", "race_base")then
                    CCLoadSprite:call("loadDynamicResourceByName", "race_base")
	                CCLoadSprite:call("loadDynamicResourceByName", "race_base2")
                    local spr = CCLoadSprite:call("createSprite",sprName)
                    if spr then
                        self.ui.m_bgNode:addChild(spr)
                    end
                end
            end
        end
        local curType = CivilizationController:getCivilizationType()
        local nowType = tonumber(self.m_nowData.type) or 1
        if curType == 0 then
            self.ui.node_cost:setVisible(false)
            self.ui.m_selectLabel:setPositionY(self.ui.node_cost:getPositionY())
            self.ui.m_selectLabel:setSystemFontSize(22)
            self.ui.m_buyButton:setEnabled(true)
        elseif curType == nowType then
            self.ui.node_cost:setVisible(false)
            self.ui.m_selectLabel:setPositionY(self.ui.node_cost:getPositionY())
            self.ui.m_selectLabel:setSystemFontSize(22)
            self.ui.m_buyButton:setEnabled(false)
        else
            self.ui.node_cost:setVisible(true)
            self.ui.m_selectLabel:setPositionY(self.ui.node_cost:getPositionY() + buttonTextPosY)

            local itemId = CivilizationController.m_changeNeedItemId
            local itemCount = 0
            local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
            if tinfo then
                itemCount = tinfo:call("getCNT") or 0
            end
            local changeCost =  itemCount.."/"..CivilizationController.m_changeNeedItemNum
            self.ui.m_numLabel:setString(changeCost)
            self.m_hasCurItem = itemCount
            -- if CivilizationController.m_changeNeedItemNum > itemCount then
            --     self.ui.m_buyButton:setEnabled(false)
            -- else
            --     self.ui.m_buyButton:setEnabled(true)
            -- end
            self.ui.m_buyButton:setEnabled(true)
        end

        self.ui.m_titleLabel:setString(getLang(self.m_nowData.name))
        self.ui.m_desLabel:setString(getLang(self.m_nowData.desc))

        -- 图片
        self.ui.m_picNode:removeAllChildren()
        if self.m_nowData.banner then
            local spr = CCLoadSprite:call("createSprite",self.m_nowData.banner..".png")
            if spr then
                self.ui.m_picNode:addChild(spr)
                spr:setScale(1.25)
            end
        end

        -- feature
        if self.m_nowData.unlock_dialog then--unlock_dialog="101000|102000|103000"
            local dialogTbl = string.split(self.m_nowData.unlock_dialog , "|")
            if dialogTbl and #dialogTbl == 3 and dialogTbl[1] and dialogTbl[2] and dialogTbl[3] then
                self.ui.m_featureLabel:setString(getLang(dialogTbl[1]))
                self.ui.m_heroLabel:setString(getLang(dialogTbl[2]))
                self.ui.m_animalLabel:setString(getLang(dialogTbl[3]))
            end
        end
        --cell
        self.ui.node_cell1:removeAllChildren()
        self.ui.node_cell2:removeAllChildren()
        self.ui.node_cell3:removeAllChildren()
        if self.m_nowData.unlock_icon and self.m_nowData.unlock_desc and self.m_nowData.unlock_id and self.m_nowData.unlock_name then
            local idTbl = string.split(self.m_nowData.unlock_id , "|")
            local descTbl = string.split(self.m_nowData.unlock_desc , "|")
            local iconTbl = string.split(self.m_nowData.unlock_icon , "|")
            local nameTbl = string.split(self.m_nowData.unlock_name, "|")
            if idTbl and descTbl and iconTbl then
                for i=1,3 do
                    local cellNum = 0
                    local tempNode = cc.Node:create()
                    if idTbl[i] and descTbl[i] and iconTbl[i] and nameTbl[i] then -- 5530015;5530016
                        self.ui["node_cell"..i]:addChild(tempNode)

                        local idSmallTbl = string.split(idTbl[i] , ";")
                        local descSmallTbl = string.split(descTbl[i] , ";")
                        local iconSmallTbl = string.split(iconTbl[i] , ";")
                        local nameSmallTbl = string.split(nameTbl[i], ";")
                        for j=1,#idSmallTbl do
                            if idSmallTbl[j] and descSmallTbl[j] and iconSmallTbl[j] then
                                local heroCell = Drequire("game.civilization.raceSetting.RaceSettingIconCell"):create(idSmallTbl[j], nameSmallTbl[j], descSmallTbl[j] , iconSmallTbl[j])
                                heroCell:setPositionX(cellNum * (cellDeltaWidth + cellWidth))
                                cellNum = cellNum + 1
                                tempNode:addChild(heroCell)
                            end
                        end
                    end
                    tempNode:setPositionX(-(cellWidth / 2 + (cellNum - 1) * (cellDeltaWidth + cellWidth) / 2))
                end
            end
        end

        self.m_partileNode:removeAllChildren()
        local partileTbl = {
            {{300, 0},{320,-250},{330,50},{210, 35}},
            {{635, 1150},{334, 115},{692, 1147},{637, 128}},
            {{320, 586},{320, 594},{791, 880}},
        }
        local nameTbl = {"zhongshiji", "weijing", "riben"}

        for i, par in pairs(partileTbl[nowType]) do
            local particle = ParticleController:call("createParticle", nameTbl[nowType]..i)
            particle:setPosition(cc.p(par[1] - 320, par[2] - 568))
            particle:setContentSize(cc.size(9999, 9999))
            self.m_partileNode:addChild(particle)
        end
    end
end

function RaceSettingView:getDataBack( tbl )
    local data = dictToLuaTable(tbl)
    if data.success == "1" then
        -- self.m_nowType = tonumber(data.infoDic.civilization_type)
        local nowType = tonumber(self.m_nowData.type) or 1
        CivilizationController:setCivilizationType(nowType)
        CivilizationController:getPrestigeDonateInfo()
        
    end
end
function RaceSettingView:onEnter()
    self:call("setTouchEnabled",true)
    registerScriptObserver(self, self.getDataBack, "Race_Setting_Refresh")
    if self.m_showType ~= 0 then
        CCCommonUtilsForLua:setHardExitEnabled(false)
    end
end

function RaceSettingView:onExit()
    self:call("setTouchEnabled",false);
    unregisterScriptObserver(self, "Race_Setting_Refresh")
    if self.m_showType ~= 0 then
        CCCommonUtilsForLua:setHardExitEnabled(true)
    end
    
end

function RaceSettingView:onTouchBegan(x, y)
    self.touchType = nil
    if (isTouchInside(self.ui.m_buildBG, x, y)) then
        self.touch_pos = self.ui.m_buildBG:convertToNodeSpace(cc.p(x, y))
        self.touchType = 1
    end
    return true
end

function RaceSettingView:onTouchEnded(x, y)
    if (isTouchInside(self.ui.m_buildBG, x, y)) then
        if self.touchType == 1 then
            local pos = self.ui.m_buildBG:convertToNodeSpace(cc.p(x, y))
            if math.abs(self.touch_pos.x - pos.x) > 100 and math.abs(self.touch_pos.y - pos.y) < 80 then
                if self.touch_pos.x > pos.x then
                    self:onLeftButtonClick()
                else
                    self:onRightButtonClick()
                end
            end
        end
    elseif self.m_showType == 0 then 
        self:call("closeSelf")
    end
end

function RaceSettingView:onRightButtonClick(  )
    self.m_nowType = self.m_nowType + 1
    if self.m_nowType > self.m_typeNum then
        self.m_nowType = 1
    end
    self.m_nowData = self.m_data[self.m_nowType]
    self:refreshUI()
end
function RaceSettingView:onLeftButtonClick(  )
    self.m_nowType = self.m_nowType - 1
    if self.m_nowType < 1 then
        self.m_nowType = self.m_typeNum
    end
    self.m_nowData = self.m_data[self.m_nowType]
    self:refreshUI()
end

function RaceSettingView:onBuyButtonClick(  )
    local curType = CivilizationController:getCivilizationType()
    local text = ""
    local nowType = tonumber(self.m_nowData.type) or 1
    if curType == 0 then
        text = getLang("5530002", getLang(self.m_nowData.name))
    else
        if curType ~= nowType and self.m_hasCurItem < CivilizationController.m_changeNeedItemNum then
            local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
            local view = ItemGetMethodView:create(tonumber(CivilizationController.m_changeNeedItemId))
            if view then
                PopupViewController:call("addPopupView", view)
            else
                local name = CCCommonUtilsForLua:getPropById(tostring(CivilizationController.m_changeNeedItemId), "name")
                local text = getLang("5530030", getLang(name))
                local dia = YesNoDialog:call("show", text)
            end

            return
        end
        local value = CivilizationController.m_changePercent - CCCommonUtilsForLua:call("getEffectValueByNum",2284) or 0
        if value < 0 then
            value = 0
        end
        text = getLang("5530003", value, getLang(self.m_nowData.name))
    end

    -- 5530027=您将选择{0}作为您的新文明，确认选择该文明？
    -- 5530028=切换文明会降低{0}%当前文明声望（不会降低声望等级）。您将选择{1}作为您的新文明，确认选择该文明？
    
    if nowType == 1 or IFDDNodeBase:call("IsDownOk", "face_race_"..(nowType - 1)) then
        if curType == 0 then
            text = getLang("5530027", getLang(self.m_nowData.name))
        else
            local value = CivilizationController.m_changePercent - CCCommonUtilsForLua:call("getEffectValueByNum",2284) or 0
            if value < 0 then
                value = 0
            end
            text = getLang("5530028", value, getLang(self.m_nowData.name))
        end
    end

    local function confirmFunc()
        self.ui.m_buyButton:setEnabled(false)
        local cmd = RaceSettingCmd.create(nowType)
        cmd:send()
    end

    local dia = YesNoDialog:call("show", text, cc.CallFunc:create(confirmFunc))
    dia:call("showCancelButton")
end

function RaceSettingView:onCloseButtonClick(  )
    self:call("closeSelf")
end

return RaceSettingView