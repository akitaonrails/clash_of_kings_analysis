
-- @Description: 纷争战场 指定服信息展示
local FactionKingdomPopView = class('FactionKingdomPopView', PopupBaseView)
function FactionKingdomPopView:ctor(params)
    CCLoadSprite:call("loadDynamicResourceByName", "NewWorldBg_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NewWorldBg_face2")
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomPopView.ccbi",0,viewSize,true
    ,{'onClickBtnOK'})
    self.m_callback = params.callback
    self:initView(params)
end

function FactionKingdomPopView:initView(params)
    self:registerTouchFuncs()
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    gNotifierCenter:listen(self.m_ctrl.m_refreshClashKingdomInfoKey, self.onGetDataBack, self)

    self:initBaseInfo()
    self.m_data = params
    local titleTxt = string.join('', '#', params.serverId, getLang('4514037'))
    self.ui.m_titleLbl:setString(titleTxt)
    self.m_ctrl:reqKindomInfoById(params.serverId)
end

function FactionKingdomPopView:initBaseInfo()
    self.ui.m_btnOK:setVisible(false)
    self.ui.m_influenceSign:setString(getLang("671977"))        -- 671977=总势力值：
    self.ui.m_selfKingdomSign:setString(getLang("52248123"))        -- 671977=总势力值：
    self.ui.m_clashStatusSign:setString(getLang("671972"))      -- 671972=王国状态：

    self:adaptLabel(self.ui.m_belongNumSign, self.ui.m_belongNumLbl)
    self:adaptLabel(self.ui.m_influenceSign, self.ui.m_influenceLbl)
    self:adaptLabel(self.ui.m_selfKingdomSign, self.ui.m_selfKingdomLbl)
    self:adaptLabel(self.ui.m_clashStatusSign, self.ui.m_clashStatusLbl)
end

function FactionKingdomPopView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function FactionKingdomPopView:onClickBtnOK()
    self:closeSelf()
    if self.m_callback then
        self.m_callback()
    end
end

function FactionKingdomPopView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function FactionKingdomPopView:onTouchMoved(x, y)
    self.touchedInView = false
end

function FactionKingdomPopView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_nodeBg, x, y) then 
        self:closeSelf()
    end
end

function FactionKingdomPopView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end


function FactionKingdomPopView:getInfoByCooperative(kingdomInfo,lang)
    return kingdomInfo.kingdomState == "3"  and  getLang("52248256")   or   lang
end 

function FactionKingdomPopView:onGetDataBack(kingdomInfo)
    local data = require("game.NewWorld.NewWorldMapMgr"):getInstance():getServerData(kingdomInfo.groupId)
    if data then
        local serverData = data[tonumber(kingdomInfo.serverId)]
        if serverData and serverData.failNum then
            if serverData.failNum == "0" then
                self.ui.m_qiyiBuff:setVisible(false)
                self.ui.m_qiyiBuffLbl:setVisible(false)
                self.ui.m_nodeParent:setPositionY(-89)
            else
                self.ui.m_nodeParent:setPositionY(-79)
                self.ui.m_qiyiBuff:setVisible(true)
                self.ui.m_qiyiBuffLbl:setVisible(true)
                self.ui.m_qiyiBuff:setString(getLang("52660597"))  
                self.ui.m_qiyiBuffLbl:setString(serverData.failNum)  
                self:adaptLabel(self.ui.m_qiyiBuff, self.ui.m_qiyiBuffLbl)
            end
        end
    end

    self.ui.m_influenceLbl:setString( self:getInfoByCooperative(kingdomInfo,kingdomInfo.kingdomScore))
    self.ui.m_selfKingdomLbl:setString(self:getInfoByCooperative(kingdomInfo,kingdomInfo.selfScore))
    self.ui.m_clashStatusLbl:setString(getLang(self.m_ctrl:getClashStateName(kingdomInfo.kingdomState)))

    local belongKingCnt = 0 
    if not table.isNilOrEmpty(kingdomInfo.belongKingdom) then
        belongKingCnt = #kingdomInfo.belongKingdom - 1
    end
    if kingdomInfo.kingdomState ~= "1" then     -- 主国
        self.ui.m_belongNumSign:setString(getLang("671976"))        -- 671976=附属国数量：
        if belongKingCnt > 0 then
            self.ui.m_belongNumLbl:setString(belongKingCnt)
        else
            self.ui.m_belongNumLbl:setString(getLang("110077"))
        end
    
    else        -- 附属国
        self.ui.m_belongNumSign:setString(getLang("671946"))
        if string.isNilOrEmpty(kingdomInfo.leaderKingdom) then
            self.ui.m_belongNumLbl:setString(getLang("110077"))
        else
            self.ui.m_belongNumLbl:setString(kingdomInfo.leaderKingdom)
        end
    end
    self:adaptLabel(self.ui.m_belongNumSign, self.ui.m_belongNumLbl)

    self.ui.m_kingMessageSign:setString(getLang("52248024"))
    local turnStr = string.join("", tostring(self.m_ctrl.factionCurTurn), "/", tostring(self.m_ctrl.factionMaxTurn))
    self.ui.m_kingMessageLbl:setString(turnStr)
    self:adaptLabel(self.ui.m_kingMessageSign, self.ui.m_kingMessageLbl)
    

    self.ui.m_selfKingdomBuff:setString(getLang("52248267")) --buff这里要修改字段
    local turnStr = string.join("", tostring(self.m_ctrl.factionCurTurn), "/", tostring(self.m_ctrl.factionMaxTurn))

    local perentBuff = self.m_ctrl:getKingdomBuff(kingdomInfo.serverId)

    self.ui.m_selfBuffLbl:setString(perentBuff)
    self:adaptLabel(self.ui.m_selfKingdomBuff, self.ui.m_selfBuffLbl)
    

    local curFactionState = self.m_ctrl:getFactionState()
    if curFactionState == FACTION_STATE.MATCHING_STATE and self.m_ctrl:isFactionKing() then
        self.ui.m_btnOK:setVisible(self.m_data.isInDeclare or self.m_data.isFight)
        local btnStr = self.m_data.isFight and getLang('108532') .. getLang('671993') or getLang('671993')
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOK, btnStr)
    end
end

function FactionKingdomPopView:adaptLabel(label1, label2)
    local px, py = label1:getPosition()
    local lblSize = label1:getContentSize()
    label2:setPosition(cc.p(px+lblSize.width, py))
end

return FactionKingdomPopView