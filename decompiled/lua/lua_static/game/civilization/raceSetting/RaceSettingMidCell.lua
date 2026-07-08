local RaceSettingBarCell = Drequire("game.civilization.raceSetting.RaceSettingBarCell")
-- bar类型
CivilCellBarIndex = 
{
    Default = 0, -- 空
    Castle = 1, -- 城堡
    Hero = 2, -- 英雄
    Dragon = 3, -- 龙
}

local cellHeight = 50
local arrorRotateAngle = 90
local topPosY = 0
local tableViewPosY = 0
local heightAdd = 20
-------------------------------------------- RaceSettingMidCell Start --------------------------------------------
local RaceSettingMidCell = class("RaceSettingMidCell", function()
    return CCTableViewCell:new()
end)

function RaceSettingMidCell:create(param , idx)
    Drequire("game.civilization.raceSetting.RaceSettingMidCell_ui"):create(self)
    topPosY = self.ui.node_top:getPositionY() - self.ui.node_bottom:getPositionY()
    tableViewPosY = self.ui.m_unfoldNode:getPositionY()
    self:createUI(param)
    self:refresh(param , idx)
    return self
end

function RaceSettingMidCell:createUI( param )
    -- 蛋疼的适配
    local scale = param.viewSize.height / 1136
    self.ui.m_shrinkJpNode:setScale(scale)
    self.ui.m_shrinkVikNode:setScale(scale)
    self.ui.m_shrinkMidNode:setScale(scale)
    self.ui.m_shrinkCnNode:setScale(scale)
    self.ui.m_commonNode:setScale(scale)
    self.ui.m_belowNode:setScale(scale)


    self.m_nowData = nil
    if param and param.params then
        self.m_nowData = param.params
    end
    if self.m_nowData.unlock and self.m_nowData.unlock == true then
        self.ui.m_noNode:setVisible(true)
        self.ui.node_common:setVisible(false)
    else
        self.ui.node_common:setVisible(true)
        self.ui.m_noNode:setVisible(false)
        self.m_nowBarIndex = 0 -- 0、空    1、城堡   2、英雄   3、龙
        self.m_cellNum = 0
        self.m_nowType = 1
        if self.m_nowData.type then
            self.m_nowType = tonumber(self.m_nowData.type)
        end
        --创建cell bar
        if self.m_nowData.unlock_dialog then
            self.ui.node_bottom:removeAllChildren()
            cellHeight = self.ui.node_bottom:getContentSize().height
            local dialogTbl = string.split(self.m_nowData.unlock_dialog , "|")
            if dialogTbl and #dialogTbl > 0 then
                for k,v in pairs(dialogTbl) do
                    self.m_cellNum = self.m_cellNum + 1
                    local cell = RaceSettingBarCell:create(self.m_cellNum , self.m_nowType , v ) -- barIndex , civilType , titleTxt
                    if cell then
                        self.ui.node_bottom:addChild(cell)
                        cell:setPositionY( - cellHeight * (self.m_cellNum - 1))
                        cell:setTag(self.m_cellNum)
                    end
                end
            end
            self:refreshTable(nil)
        end
        -- --title & kingPic
        if self.m_nowData.name and self.m_nowData.desc then
            self.ui.m_nameLabel:setString(getLang(self.m_nowData.name))
            if self.m_nowType then
                if self.m_nowType == 1 then
                    self.ui.m_nameLabel:setColor(cc.c3b(160,175,188))
                    self.ui.m_nameLabel:setPositionY(850)
                elseif self.m_nowType == 2 then
                    self.ui.m_nameLabel:setColor(cc.c3b(217,211,211))
                    self.ui.m_nameLabel:setPositionY(850)
                elseif self.m_nowType == 3 then
                    self.ui.m_nameLabel:setColor(cc.c3b(180,158,54))
                    self.ui.m_nameLabel:setPositionY(850)
                elseif self.m_nowType == 4 then
                    self.ui.m_nameLabel:setColor(cc.c3b(156, 147, 99))
                    self.ui.m_nameLabel:setPositionY(830)
                elseif self.m_nowType == 5 then
                    self.ui.m_nameLabel:setColor(cc.c3b(217,211,211))
                    self.ui.m_nameLabel:setPositionY(815)
                end
            end
            self.ui.m_desLabel:setString(getLang(self.m_nowData.desc))
        end
        if self.m_nowData.unlock_icon and self.ui.m_picNode:isVisible() then
            --spine动画
            
            -- local iconTbl = string.split(self.m_nowData.unlock_icon , "|")
            -- if iconTbl and #iconTbl >= 4 then
                self.ui.m_picNode:removeAllChildren()
                local kingSpr = self:getSpine()
                if kingSpr then
                    self.ui.m_picNode:addChild(kingSpr)
                    kingSpr:setZOrder(-10)
                end
                if self.m_nowType == 2 then
                    self.ui.m_picNode:setScaleX(-1)
                else
                    self.ui.m_picNode:setScaleX(1)
                end
                if self.m_nowType == 4 then 
                    self.ui.m_picNode:setPositionY(-100)
                else
                    self.ui.m_picNode:setPositionY(-45.0)
                end
            -- end
        end
        if self.m_nowData.type then
            local particleNode1 = self.ui.m_midFireNode1
            local particleNode2 = self.ui.m_midFireNode2
            local nameTbl = {"civil_mid_", "civil_vik_", "civil_jp_", "civil_cn_", "civil_arab_"}
            local particleNum = 3
            --bg
            local bg = self.ui.m_spr_bg_jp
            if tonumber(self.m_nowData.type) == 1 then
                self.ui.m_vikNode:setVisible(false)
                self.ui.m_midNode:setVisible(true)
                self.ui.m_jpNode:setVisible(false)
                self.ui.m_cnNode:setVisible(false)
                self.ui.m_arabNode:setVisible(false)
                bg = self.ui.m_spr_bg_mid
            elseif tonumber(self.m_nowData.type) == 2 then
                self.ui.m_midNode:setVisible(false)
                self.ui.m_vikNode:setVisible(true)
                self.ui.m_jpNode:setVisible(false)
                self.ui.m_cnNode:setVisible(false)
                self.ui.m_arabNode:setVisible(false)
                particleNode1 = self.ui.m_vikFireNode1
                particleNode2 = self.ui.m_vikFireNode2
                bg = self.ui.m_spr_bg_vik
            elseif tonumber(self.m_nowData.type) == 3 then
                self.ui.m_midNode:setVisible(false)
                self.ui.m_vikNode:setVisible(false)
                self.ui.m_jpNode:setVisible(true)
                self.ui.m_cnNode:setVisible(false)
                self.ui.m_arabNode:setVisible(false)
                particleNode1 = self.ui.m_jpFireNode1
                particleNode2 = self.ui.m_jpFireNode2
                particleNum = 2
                bg = self.ui.m_spr_bg_jp
            elseif tonumber(self.m_nowData.type) == 4 then 
                self.ui.m_midNode:setVisible(false)
                self.ui.m_vikNode:setVisible(false)
                self.ui.m_jpNode:setVisible(false)
                self.ui.m_cnNode:setVisible(true)
                self.ui.m_arabNode:setVisible(false)
                self.ui.m_cnParNode:removeAllChildren()
                local particle = ParticleController:call("createParticle", nameTbl[tonumber(self.m_nowData.type)]..1)
                self.ui.m_cnParNode:addChild(particle)
                bg = self.ui.m_spr_bg_cn
            elseif tonumber(self.m_nowData.type) == 5 then
                self.ui.m_vikNode:setVisible(false)
                self.ui.m_midNode:setVisible(false)
                self.ui.m_jpNode:setVisible(false)
                self.ui.m_cnNode:setVisible(false)
                self.ui.m_arabNode:setVisible(true)
                bg = self.ui.m_spr_bg_arab
            end

            if bg then
                local bgSize = bg:getContentSize()
                bg:setScaleX(param.viewSize.width / bgSize.width)
                bg:setScaleY(param.viewSize.height / bgSize.height)
            end

            if particleNode1 and particleNode2 then
                particleNode1:removeAllChildren()
                particleNode2:removeAllChildren()
                for i=1,particleNum do
                    local particle = ParticleController:call("createParticle", nameTbl[tonumber(self.m_nowData.type)]..i)
                    if particle then
                        particle:setPosition(cc.p(0, 0))
                        particle:setContentSize(cc.size(9999, 9999))
                        particleNode1:addChild(particle)
                    end
                    local particle2 = ParticleController:call("createParticle", nameTbl[tonumber(self.m_nowData.type)]..i)
                    if particle2 then
                        particle2:setPosition(cc.p(0, 0))
                        particle2:setContentSize(cc.size(9999, 9999))
                        particleNode2:addChild(particle2)
                    end
                end
            end
        end
    end
end

function RaceSettingMidCell:getSpine(  )
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local spineName = ""
    if self.m_nowType == 1 then
        spineName = "race_mid"
    elseif self.m_nowType == 2 then
        spineName = "race_vik"
    elseif self.m_nowType == 3 then
        spineName = "race_jp"
    elseif self.m_nowType == 4 then 
        spineName = "race_china"
    elseif self.m_nowType == 5 then 
        spineName = "race_arab"
    end
    actionName = "animation"
    local skin_file = rootPath..spineName..".atlas"
    local skin_json = rootPath..spineName..".json"
    if cc.FileUtils:getInstance():isFileExist(skin_json) and cc.FileUtils:getInstance():isFileExist(skin_file)
        then
        local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if animationObj then
            animationObj:setAnimation(0, actionName, true)
            -- animationObj:setScale(0.5)
            animationObj:setContentSize(cc.size(99999, 99999))
        end
        if self.m_nowType == 5 then
            animationObj:setPositionY(-280)
        end
        return animationObj
    end
    return nil
end
function RaceSettingMidCell:refresh(param , idx)
    self:createUI(param)
end

function RaceSettingMidCell:onEnter()
    registerScriptObserver(self, self.getBarClickBack, "raceSetting_Bar_Clicked")
end

function RaceSettingMidCell:onExit()
    unregisterScriptObserver(self, "raceSetting_Bar_Clicked")
end

function RaceSettingMidCell:getBarClickBack( tbl )
    local data = dictToLuaTable(tbl)
    if data.barIndex and data.civilType and self.m_nowType == tonumber(data.civilType) then
        local touchedBarIndex = tonumber(data.barIndex)
        if touchedBarIndex == self.m_nowBarIndex then
            self.m_nowBarIndex = CivilCellBarIndex.Default
        else
            self.m_nowBarIndex = touchedBarIndex
        end
        self:refreshUI()
    end
end

function RaceSettingMidCell:setTableTouchEnabled( flag )
    self.ui.m_listTableView:setTouchEnabled(flag)
end

function RaceSettingMidCell:refreshTable( data )
    if not data then
        self.ui.m_desNode:setVisible(true)
        self.ui.m_unfoldNode:setVisible(false)
    else
        self.ui.m_desNode:setVisible(false)
        self.ui.m_unfoldNode:setVisible(true)
        if data and #data == 4 then
            local nameTbl = string.split(data[1] , ";")
            local descTbl = string.split(data[2] , ";")
            local iconTbl = string.split(data[3] , ";")
            local specialTbl = string.split(data[4] , ";")
            if #nameTbl == #descTbl and #nameTbl == #iconTbl and #nameTbl == #specialTbl then
                self.m_sourceTbl = {}
                for k,v in pairs(nameTbl) do
                    local cellData = {}
                    cellData.name = nameTbl[k]
                    cellData.desc = descTbl[k]
                    cellData.special = specialTbl[k]
                    cellData.icon = iconTbl[k]
                    cellData.type = self.m_nowType
                    table.insert(self.m_sourceTbl , cellData)
                end
                self.ui:setTableViewDataSource("m_listTableView", self.m_sourceTbl)
            end
        end
    end
end

function RaceSettingMidCell:refreshUI(  )
    if self.m_nowData then
        --icon
        if self.m_nowData.unlock_name and self.m_nowData.unlock_desc and self.m_nowData.unlock_icon and self.m_nowData.unlock_special_dialog then
            self.m_nameTbl = string.split(self.m_nowData.unlock_name , "|")
            self.m_descTbl = string.split(self.m_nowData.unlock_desc , "|")
            self.m_iconTbl = string.split(self.m_nowData.unlock_icon , "|")
            self.m_specialTbl = string.split(self.m_nowData.unlock_special_dialog , "|")
            if not self.m_nameTbl or not self.m_descTbl or not self.m_iconTbl or not self.m_specialTbl then
                return false
            end
        end
        --posY
        if self.m_cellNum > 0 then
            if self.m_nowBarIndex == CivilCellBarIndex.Default then 
                for i=1,self.m_cellNum do
                    local cell = self.ui.node_bottom:getChildByTag(i)
                    if cell then
                        cell:setPositionY( - cellHeight * (i - 1))
                        cell:setArrorRotate(0)
                    end
                end
                self.ui.m_unfoldNode:setPositionY(tableViewPosY)
                self:refreshTable(nil)
            elseif self.m_nowBarIndex == CivilCellBarIndex.Castle then 
                local cell1 = self.ui.node_bottom:getChildByTag(1)
                if cell1 then
                    cell1:setPositionY(topPosY)
                    cell1:setArrorRotate(arrorRotateAngle)
                end
                local cell2 = self.ui.node_bottom:getChildByTag(2)
                if cell2 then
                    cell2:setPositionY(- cellHeight)
                    cell2:setArrorRotate(0)
                end
                local cell3 = self.ui.node_bottom:getChildByTag(3)
                if cell3 then
                    cell3:setPositionY(- cellHeight * 2)
                    cell3:setArrorRotate(0)
                end
                self.ui.m_unfoldNode:setPositionY(tableViewPosY-cellHeight)
            elseif self.m_nowBarIndex == CivilCellBarIndex.Hero then 
                local cell1 = self.ui.node_bottom:getChildByTag(1)
                if cell1 then
                    cell1:setPositionY(topPosY)
                    cell1:setArrorRotate(0)
                end
                local cell2 = self.ui.node_bottom:getChildByTag(2)
                if cell2 then
                    cell2:setPositionY(topPosY - cellHeight)
                    cell2:setArrorRotate(arrorRotateAngle)
                end
                local cell3 = self.ui.node_bottom:getChildByTag(3)
                if cell3 then
                    cell3:setPositionY(- cellHeight * 2)
                    cell3:setArrorRotate(0)
                end
                self.ui.m_unfoldNode:setPositionY(tableViewPosY-cellHeight * 2)
            elseif self.m_nowBarIndex == CivilCellBarIndex.Dragon then 
                local cell1 = self.ui.node_bottom:getChildByTag(1)
                if cell1 then
                    cell1:setPositionY(topPosY)
                    cell1:setArrorRotate(0)
                end
                local cell2 = self.ui.node_bottom:getChildByTag(2)
                if cell2 then
                    cell2:setPositionY(topPosY - cellHeight)
                    cell2:setArrorRotate(0)
                end
                local cell3 = self.ui.node_bottom:getChildByTag(3)
                if cell3 then
                    cell3:setPositionY(topPosY - cellHeight * 2)
                    cell3:setArrorRotate(arrorRotateAngle)
                end
                self.ui.m_unfoldNode:setPositionY(tableViewPosY-cellHeight * 3)
            end
            if self.m_nowBarIndex ~= CivilCellBarIndex.Default then
                if self.m_nameTbl and self.m_descTbl and self.m_iconTbl and self.m_specialTbl and self.m_nameTbl[self.m_nowBarIndex + 1] and self.m_descTbl[self.m_nowBarIndex + 1] and self.m_iconTbl[self.m_nowBarIndex + 1] and self.m_specialTbl[self.m_nowBarIndex + 1] then
                    local tbl = {}
                    table.insert(tbl , self.m_nameTbl[self.m_nowBarIndex + 1])
                    table.insert(tbl , self.m_descTbl[self.m_nowBarIndex + 1])
                    table.insert(tbl , self.m_iconTbl[self.m_nowBarIndex + 1])
                    table.insert(tbl , self.m_specialTbl[self.m_nowBarIndex + 1])
                    self:refreshTable(tbl)
                end
            end
        end
    end
end

function RaceSettingMidCell:cellSizeForTable(tab, idx)
    if self.m_sourceTbl[idx + 1] and self.m_sourceTbl[idx + 1].desc and self.m_sourceTbl[idx + 1].special then
        local desc = self.m_sourceTbl[idx + 1].desc
        local special = self.m_sourceTbl[idx + 1].special
        local dateLabel = IFHyperlinkText:call("create","<s 18>"..getLang(special) .. "<n> <n>" .. getLang(desc),cc.size(370,0), false, false)
        local labelHeight = dateLabel:getContentSize().height
        if labelHeight > 200 then
            local cellHeight = labelHeight + 400 + heightAdd
            cellHeight = math.max(cellHeight , 600)
            return 400 , cellHeight
        end
    end
    return 400 , 600
end

-------------------------------------------- RaceSettingMidCell End --------------------------------------------

return RaceSettingMidCell