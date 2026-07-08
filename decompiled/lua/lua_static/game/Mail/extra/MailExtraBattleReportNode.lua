-- @Author: yuanjinjuan
-- @Date: 2025-10-17 16:09:05
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2025-10-17 16:09:05
-- mvp node
local MailExtraBattleReportNode = class("MailExtraBattleReportNode", cc.Node)
local MailExtraManager = require('game.Mail.extra.MailExtraManager')
function MailExtraBattleReportNode:create(mailInfo, dictData)
    CCLoadSprite:call("loadDynamicResourceByName", "MailOther_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
    local node = MailExtraBattleReportNode.new()
    CCBLoadFile('MailExtraBattleReportNode', node)
    if node:initNode(mailInfo, dictData) then
        return node
    end
end

function MailExtraBattleReportNode:initNode(mailInfo, dictData)
    registerNodeEventHandler(self)
    self.control = MailExtraManager:getInstance()

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)


    self.mailInfo = mailInfo
    self.m_uid = mailInfo:getProperty('uid')
   -- self.data = dictToLuaTable(dictData)
  
    --self:setPositionY(tonumber(self.data.totalH))
    self.prosCellH = 30
    local rankList = self.mailInfo:getProperty('rankList')
    self.m_data = {}
    if rankList then
        for _,v in ipairs(arrayToLuaTable(rankList) or {}) do
            
            table.insert(self.m_data, v)
        end
    end

    -- local atk = self.mailInfo:getProperty('atk')
    -- local def = self.mailInfo:getProperty('def')
    -- atk = dictToLuaTable(atk)
    -- def = dictToLuaTable(def)
    -- -- if string.isNilOrEmpty(atkMVP.armyId) then
    -- --     atk = {}
    -- -- end
    -- -- if string.isNilOrEmpty(defMVP.armyId) then
    -- --     def = {}
    -- -- end

    -- --if not CCCommonUtilsForLua:isFunOpenByKey("Green_VisualBattleReport_Test") then 
    --     if table.isNilOrEmpty(atk) and table.isNilOrEmpty(def) then
    --         return false
    --     end
    -- --end 
    -- self.atk = atk
    -- self.def = def
  
    -- self:setContent()

    return true
end

function MailExtraBattleReportNode:addGraphicNode()
   
end

function MailExtraBattleReportNode:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    if isTouchInsideVis( self.m_posText1, x, y) or  isTouchInsideVis( self.m_posText2, x, y) then
        return true
    end
 
    return false
 end
 

function MailExtraBattleReportNode:onTouchMoved(x, y)
end

function MailExtraBattleReportNode:onTouchEnded(x, y)
    if  isTouchInsideVis( self.m_posText1, x, y) and #self.m_dataArray > 0 then
        self:gotoTile(self.m_dataArray[1].nodeId)
    elseif isTouchInsideVis( self.m_posText2, x, y) and #self.m_dataArray > 0  then
        self:gotoTile(self.m_dataArray[2].nodeId)
    end
end


function MailExtraBattleReportNode:setContent()
    local atk = self.atk
    local def = self.def

    local attUser = dictToLuaTable(self.mailInfo:getProperty("attUser"))
    local defUser = dictToLuaTable(self.mailInfo:getProperty("defUser"))

    local userArray = {attUser,defUser}
    local dataArray = {atk, def}
    if not self.isAtk then
        dataArray = {def, atk}
        userArray = {defUser,attUser}
    end
    
    self.m_dataArray = dataArray
    local maxPros = 0
    for i = 1, 2 do
        if table.isNilOrEmpty(userArray[i]) then
          --if  not CCCommonUtilsForLua:isFunOpenByKey("Green_VisualBattleReport_Test") then 
            self['m_playerNode'..i]:setVisible(false)
          --end 
        else
            local userData = userArray[i]
            local data = dataArray[i]
           
            local npcUid = userData.uid
            if data.isNPC then
                local npc = HolyLandController:getInstance():getConfigModel():getNpcById(npcUid)
                if npc then
                    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(npc.icon..".png")
                    --if sf then
                        self["m_picNode"..i]:setVisible(true)
             
                        local headSpr = CCLoadSprite:call("createSprite", npc.icon..".png", CCLoadSpriteType_HEAD_ICON)
                        self["m_picNode"..i]:removeAllChildren()
                        CCCommonUtilsForLua:setSpriteMaxSize(headSpr, 95, false)
                        self["m_picNode"..i]:addChild(headSpr)
                        self["m_picNode"..i]:setScale(0.7)
                    --end
                    
                    self["m_nameText"..i]:setString(getLang(npc.dialog))
                end
            else
                self["m_picNode"..i]:setVisible(true)
                self["m_picNode"..i]:setScale(0.7)
                local headSpr = CCLoadSprite:call("createSprite", userData.pic..".png", CCLoadSpriteType_HEAD_ICON)
                self["m_picNode"..i]:removeAllChildren()
                CCCommonUtilsForLua:setSpriteMaxSize(headSpr, 95, false)
                self["m_picNode"..i]:addChild(headSpr)

                self["m_nameText"..i]:setString(userData.name)
            end
            local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(data.nodeId)
			if nodeCfg then
                 self["m_posText"..i]:setString(getLang(nodeCfg.name))
			end
           

            self["m_powerText"..i]:setString(getLang("102163")..":-"..CC_CMDITOA(data.armyPower))
            self["m_killNumText"..i]:setString(data.killDead)
            self["m_loseNumText"..i]:setString(data.dead)
            self["m_woundedNumText"..i]:setString("0")
            self["m_surplusNumText"..i]:setString(data.curHp)
            self["m_healNumText"..i]:setString("0")
            self["m_trapLossNum"..i]:setString("0")
            local maxCtWin = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_fight","k5"))
     
            if tonumber(data.ctWinNum) >= maxCtWin then
                 local iconSpr = CCLoadSprite:createSprite("zhanbao_liansheng.png")
                if iconSpr then
                    iconSpr:setAnchorPoint(0.5,0.5)
                    self["m_ctWinNumNode"..i]:addChild(iconSpr)
                end
                local label = CCLabelIF:call("create1", "x"..data.ctWinNum)
                label:call("setFontSize", 20)
                label:call("setColor",cc.c3b(0,0,0))
                label:setPositionY(-15)
                self["m_ctWinNumNode"..i]:addChild(label)
            end
        end

        self["m_killText"..i]:setString(getLang("105543"))
        self["m_loseText"..i]:setString(getLang("105544"))
        self["m_woundedText"..i]:setString(getLang("105545"))
        self["m_surplusText"..i]:setString(getLang("114113"))
        self["m_healText"..i]:setString(getLang("111402"))
        self["m_trapLossTxt"..i]:setString(getLang("105555"))
    end
    
    self.addHeight = 15
end

function MailExtraBattleReportNode:onClickArmyRank(pSender)
 
end

function MailExtraBattleReportNode:onClickProsRules( pSender )
   
end

function MailExtraBattleReportNode:getHeight()
    return 0
end

function MailExtraBattleReportNode:gotoTile(nodeId)
    PopupViewController:call("removeAllPopupView")
    HolyLandMapView:call("instance"):locateToCityWithWarSituation(nodeId)
end


function MailExtraBattleReportNode:onEnter()
    
    
end

function MailExtraBattleReportNode:onExit()
   
end

return MailExtraBattleReportNode