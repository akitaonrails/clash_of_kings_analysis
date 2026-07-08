--@Description: 驻守部队详情
--@Author: HanXiaoQiang
--@Date: 2019-12-27 16:56:45
--@LastEditTime: 2019-12-27 16:57:21
--@LastEditors: HanXiaoQiang
local CiviMiracleDefenceMarchDetailView = class("CiviMiracleDefenceMarchDetailView",PopupBaseView)

local CellWidth = 640 --cell宽度
local CellHeiqishiHeight = 165 --cell黑骑士标题高度
local CellPlayerHeight = 85 --cell玩家标题高度
local CellColumnHeight = 100 --cell部队详情一行高度


function CiviMiracleDefenceMarchDetailView:create( )
    local view = CiviMiracleDefenceMarchDetailView.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceMarchDetailView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function CiviMiracleDefenceMarchDetailView:initView()
    self.ctl = DataController.CiviMiracleDefenceController
    CCLoadSprite:call("loadDynamicResourceByName", CiviMiracleConstData.dynamicRes)  
    local CiviMiracleManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
    self.m_pointId = atoi(CiviMiracleManager.pointIndex)
    if self.m_pointId > 0 then
        self.ctl:sendReqServerCmd(CiviMiracleConstData.MESSAGE_TYPE[5],{pointId = self.m_pointId})
    end
    local spriteName = CiviMiracleManager.getMiracleBuildPictureByState()    
    if CCLoadSprite:call("getSF", spriteName) then
        self.ui.m_buildSpr:setSpriteFrame(CCLoadSprite:call("getSF", spriteName))                         
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_reportBtn, getLang("10300071"))

    self:initProgress()
    return true
end

function CiviMiracleDefenceMarchDetailView:initProgress()
    self.m_inspectorArr = {}
    if self.ui.m_hpBar then
        self.ui.m_hpBar = tolua.cast(self.ui.m_hpBar, "cc.ProgressTimer")
        self.ui.m_hpBar:setPercentage(self.ctl:getBuildCurHP()/self.ctl:getBuildMaxHP()*100)
    end
    self.ui.m_hpLabel:setString(getLang("10300047",self.ctl:getBuildCurHP(),self.ctl:getBuildMaxHP()))
    self.m_delta = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config", "civilMiracleDef", "k1"))
    if self.m_delta > 0 then
        self.ui.m_inspectorRoot:removeAllChildren()
        local count = math.round(self.ctl:getBuildMaxHP()/self.m_delta) - 1
        local limit = math.ceil(self.ctl:getBuildCurHP()/self.m_delta) - 1
        for i = 1, count do
            local sprite = CCLoadSprite:createSprite("PRO_huangse.png")
            sprite:setPositionX(240/(count+1)*i)
            sprite:setScale(0.7, 4)
            -- CCCommonUtilsForLua:setSpriteGray(sprite, true)
            self.ui.m_inspectorRoot:addChild(sprite)
            table.insert(self.m_inspectorArr, sprite)
            if i > limit then
                sprite:setVisible(false)
            end
        end
    end
end

function CiviMiracleDefenceMarchDetailView:updateProgress()
    if self.ui.m_hpBar then
        self.ui.m_hpBar:setPercentage(self.ctl:getBuildCurHP()/self.ctl:getBuildMaxHP()*100)
    end
    if self.m_inspectorArr then
        local limit = math.ceil(self.ctl:getBuildCurHP()/self.m_delta) - 1
        for index, sprite in ipairs(self.m_inspectorArr) do
            sprite:setVisible(index <= limit)
        end
        self.ui.m_hpLabel:setString(getLang("10300047",self.ctl:getBuildCurHP(),self.ctl:getBuildMaxHP()))
    end
end

function CiviMiracleDefenceMarchDetailView:onEnter()
    registerScriptObserver(self,self.refreshView,CiviMiracleConstData.refreshMarchDetailView)
end

function CiviMiracleDefenceMarchDetailView:onExit()
    unregisterScriptObserver(self,CiviMiracleConstData.refreshMarchDetailView)
end

function CiviMiracleDefenceMarchDetailView:refreshView( dict )    
    --计算部队总数
    local function getTotalSoldiers(soldiers)
        local res = 0
        for k,v in pairs(soldiers or {}) do
            res = res + tonumber(v.count)
        end
        return res
    end

    local data = dictToLuaTable(dict)      
    self.marchMembers = clone(data.members) or {}
    --设置驻守部队信息
    for k,v in pairs(self.marchMembers) do
        v.parent = self
        v.isHeiqishi = false
        v.isOpen = false
        v.column = (v.newGeneral and 1 or 0) + (v.petDragon and 1 or 0) + (v.aormationId and v.aormationId ~= "" and 1 or 0)
        v.column = math.ceil((v.column + #v.soldiers) / 2)
    end  

    --添加黑骑士信息
    if data.civiDef then
        local armyData = clone(data.civiDef)
        armyData.totalTroops = getTotalSoldiers(armyData.soldiers)
        armyData.parent = self
        armyData.isHeiqishi = true
        armyData.isOpen = false
        armyData.column = math.ceil(#armyData.soldiers / 2)
        self.ctl:setCurRound(tonumber(armyData.round))
        table.insert(self.marchMembers, 1, armyData )
    end
    self.ui:setTableViewDataSource("m_tableView",self.marchMembers) 
    self:updateProgress()
    
    self.ui.m_buildValue:setString(CC_CMDITOAL(self.ctl:getCurDef()).."/"..CC_CMDITOAL(self.ctl:getMaxDef()))
    local totalTroops = atoi(data.totalTroops)
    --部队数量
    self.ui.m_soldierNumTxt:setString(CC_CMDITOAL(totalTroops).."/"..CC_CMDITOAL(self.ctl:getMaxTroopsNum()*self.ctl:getMaxArmsNum()))
    --城防值
    self.ui.m_HPTxt:setString(getLang("10300047",self.ctl:getBuildCurHP(),self.ctl:getBuildMaxHP()))
    --驻守部队数量
    self.ui.m_marchNum:setString(getLang("10300048",#(data.members or {})))
    --波次
    self.ui.m_roundNum:setString(getLang("10300049",self.ctl:getCurRound(),self.ctl:getMaxRound()))
end

function CiviMiracleDefenceMarchDetailView:cellSizeForTable(tbl, idx)
    local cellData = self.marchMembers[idx+1]
    if cellData and cellData.isHeiqishi then
        if cellData.isOpen then
            return CellWidth, CellHeiqishiHeight + CellColumnHeight * cellData.column
        end
        return CellWidth,CellHeiqishiHeight
    end

    if cellData.isOpen then
        return CellWidth, CellPlayerHeight + CellColumnHeight * cellData.column
    end
    return CellWidth, CellPlayerHeight    
end

function CiviMiracleDefenceMarchDetailView:onClickFlodTroopBtn(index)
    local cellData = self.marchMembers[index]
    if not cellData then
        return
    end
    cellData.isOpen = not cellData.isOpen
    local offset = self.ui.m_tableView:getContentOffset()
    if cellData.isOpen then
        offset.y = offset.y - CellColumnHeight * cellData.column
    else
        offset.y = offset.y + CellColumnHeight * cellData.column
    end
    self.ui:setTableViewDataSource("m_tableView",self.marchMembers)
    self.ui.m_tableView:setContentOffset(offset)
end

function CiviMiracleDefenceMarchDetailView:onClickReportBtn()
    self.ctl:openReportView()
end

return CiviMiracleDefenceMarchDetailView


