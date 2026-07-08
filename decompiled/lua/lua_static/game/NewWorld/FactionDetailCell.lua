local FactionDetailCell = class("FactionDetailCell", cc.TableViewCell)

function FactionDetailCell:create()
    local view = FactionDetailCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"FactionDetailCell.ccbi",1,nil,true,{
		"onMasClick", "onPosClick","onClickbuff"}
	)
    view:initView()
    return view
end

function FactionDetailCell:ctor()
    -- self.ctrl = require("game.NightCity.control.NCTaskController").getInstance()
     
end

function FactionDetailCell:initView()
    self.ui.m_nameSign:setString(getLang("671945"))
    self.ui.m_clashSign:setString(getLang("671946"))
    local posX = self.ui.m_clashSign:getPositionX()
    local lblSize = self.ui.m_nameSign:getContentSize()
    self.ui.m_nameLbl:setPositionX(posX + lblSize.width + 4)
    local lblSize = self.ui.m_clashSign:getContentSize()
    self.ui.m_clashLbl:setPositionX(posX + lblSize.width + 4)

    self.ui.m_buildValueLbl:setString(getLang("165040",""))
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnMass, getLang("132119"))
end

function FactionDetailCell:refreshCell(info, idx)
    self.m_info = info.info
    self.m_parent = info.parent
    local name = self.m_ctrl:getNameByIndex(self.m_info.clashIndex)
    self.ui.m_nameLbl:setString(name)
    self.m_cellName = name
    self.ui.m_clashLbl:setString(tostring(self.m_info.occupyFaction))

    local m_maxDefence = self.m_info.maxDefence + self.m_info.fortuneAddDefence
    local m_curDefence = self.m_info.curDefence + self.m_info.fortuneAddDefence
    local rMaxNum = m_maxDefence - m_curDefence
    local recoverDefence = self.m_info.recoverDefence
    recoverDefence = math.min(rMaxNum, recoverDefence)
    local scale = m_curDefence / m_maxDefence
    self.ui.m_progress:setScaleX(scale)
    local progressStr = tostring(m_curDefence) .." / "..tostring(m_maxDefence)
    
    local showrRecoverDef = m_curDefence ~= m_maxDefence and recoverDefence>0
    local recoverDefStr = showrRecoverDef and ("+"..recoverDefence) or ""
    progressStr = string.format("%s%s/%s",tostring(m_curDefence), recoverDefStr, tostring(m_maxDefence))
    self.ui.m_progressLbl:setString(progressStr)
    self.ui.m_progressRecover:setVisible(showrRecoverDef)
    if showrRecoverDef then
        local size = self.ui.m_progress:getContentSize()
        local addScale = recoverDefence / m_maxDefence
        self.ui.m_progressRecover:setScaleX(addScale)
        local startPosX = self.ui.m_progress:getPositionX()
        local posX = scale * size.width
        self.ui.m_progressRecover:setPositionX(posX+startPosX)
    end

    local point = WorldController:call("getPointByIndex", self.m_info.pointId)
    self.ui.m_pointLbl:setString(getLang("113104", tostring(point.x), tostring(point.y)))

    local strPic = self.m_ctrl:getIconByIndex(self.m_info.clashIndex)
	self.ui.m_iconSpr:setSpriteFrame(CCLoadSprite:call("loadResource", strPic, CCLoadSpriteType.CCLoadSpriteType_AVATARICON))
	self.ui.m_iconSpr:setScale(1.5)
    self:refreshState()
end

function FactionDetailCell:refreshState()
    local callBackParam = {{func=function (  )
        self:refreshState()
    end}}
    local curTime = getTimeStamp()
    local curState = atoi(self.m_info.state)
    local kingdomInfo = self.m_ctrl:getFactionKingdomInfoData()
    local curFactionState = self.m_ctrl:getFactionState()
    self.ui.m_timeInfoLbl:setString('')
    if curFactionState == FACTION_STATE.WAITING_STATE
    or curFactionState == FACTION_STATE.MATCHING_STATE
    or curFactionState == FACTION_STATE.ANNOUNCING_STATE then
        if self.m_info.nextFightTime > 0 then
            -- 671950=距离纷争阶段开始还有：
            utils.attachCDForLabel( self.ui.m_timeInfoLbl,self.m_info.nextFightTime,nil,nil,nil,'671950' )
        end
    elseif curFactionState == FACTION_STATE.FIGHTING_STATE then
        if curState == CLASH_CIVI_STATE.FIGH_STATE then
            if self.m_info.crashEndTime > curTime then
                -- 671951=距离所有权变更还有：
                utils.attachCDForLabel( self.ui.m_timeInfoLbl,self.m_info.crashEndTime,callBackParam,nil,nil,'671951' )
            elseif self.m_info.endTime > 0 then
                -- 671949=距离纷争结束还有：
                utils.attachCDForLabel( self.ui.m_timeInfoLbl,self.m_info.endTime,nil,nil,nil,'671949' )
            end
        elseif curState == CLASH_CIVI_STATE.END_STATE then
            local name = self.m_ctrl:getNameByIndex(self.m_info.clashIndex)
            self.ui.m_timeInfoLbl:setString(getLang("115335", name))
        end
    elseif curFactionState == FACTION_STATE.AWARD_STATE then
        local endTime = atoi(kingdomInfo.endTime) / 1000
        if endTime > 0 then
            -- 52248094=距离结算阶段结束还有：\n{0}
            utils.attachCDForLabel( self.ui.m_timeInfoLbl,endTime,callBackParam,nil,nil,'52248094' )
        end
    elseif curFactionState == FACTION_STATE.FINAL_RANK_STATE then
        local endTime = atoi(kingdomInfo.endTime) / 1000
        if endTime > 0 then
            -- 52248095=距离冲刺阶段结束还有：\n{0}
            utils.attachCDForLabel( self.ui.m_timeInfoLbl,endTime,callBackParam,nil,nil,'52248095' )
        end
    end
end

function FactionDetailCell:onMasClick()
    self.m_ctrl:showMassView({index = self.m_info.clashIndex})
end

function FactionDetailCell:onPosClick()
    local pointIndex = tonumber(self.m_info.pointId) or 0
	local point = WorldController:call("getPointByIndex", pointIndex)
    PopupViewController:call("forceClearAll", true)
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        WorldMapView:call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, self.m_info.pointId)
    end
end

function FactionDetailCell:onClickbuff( ... )
    local view = Drequire("game.NewWorld.FactionDetailCellEffectView"):create(self.m_info, self.m_cellName)
    PopupViewController:call("addPopupView", view)
end

return FactionDetailCell