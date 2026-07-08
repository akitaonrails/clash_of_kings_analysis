local Glory6Manager = require("game.Glory6.Glory6Manager")
local GeocentricTreasureMgr = require("game.activity.GeocentricTreasure.GeocentricTreasureMgr").getInstance()
local KpiRedDotMgr = require("game.RedDotMgr.KpiActRedDotMgr").getInstance()
Glory6StrengthenPopupView_v2025 = class("Glory6StrengthenPopupView_v2025", function()
        return PopupBaseView:create()
    end
)
Glory6StrengthenPopupView_v2025.__index = Glory6StrengthenPopupView_v2025

local cellHeight = 20
local cellWidthSide = 5
local pregressWidth = 400
local MAX_SPRITE_TAG = 10000
--------------------------- 强化信息 Start ---------------------------
Glory6StrengthenMakeCmd = class("Glory6StrengthenMakeCmd", LuaCommandBase)
function Glory6StrengthenMakeCmd.create(uuid)
   MyPrint("cjy Glory6StrengthenMakeCmd")
    local ret = Glory6StrengthenMakeCmd.new()
    ret:initWithName("strengthen.upgrade")
    ret:putParam("uuid", CCString:create(uuid))
    return ret
end

function Glory6StrengthenMakeCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "strengthen.upgrade" then
        return false
    end
    --dump("Glory6StrengthenMakeCmd:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        --dump("Glory6StrengthenMakeCmd.create no params...")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)
    if tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    require("game.Glory6.Glory6Manager").updateReduceData(tbl)
    require("game.Glory6.Glory6Manager").updateBlessData(tbl,true)
    CCSafeNotificationCenter:postNotification("Glory6_strengthen_make",params)

    return true
end
--------------------------- 强化信息 End ---------------------------

------------------------------------------ Glory6StrengthenPopupView_v2025 Start --------------------------------------------

function Glory6StrengthenPopupView_v2025:create(armyId,origonSkillId,isTransfer)
    local view = Glory6StrengthenPopupView_v2025.new()
    if view:initView( armyId,origonSkillId,isTransfer) == false then
        return nil
    end
    return view
end

function Glory6StrengthenPopupView_v2025:initView( armyId,origonSkillId,isTransfer)
    if self:init(true, 0) == false then
       --MyPrint("Glory6StrengthenPopupView_v2025 init error")
        return false
    end
    CCLoadSprite:call("loadDynamicResourceByName", "SoldierRecruitment_slow_face")
    
    self.m_glory6_strengthen_v2 = CCCommonUtilsForLua:isFunOpenByKey("glory6_strengthen_v2")
    self.isTransfer = isTransfer
    self:setHDPanelFlag(true)
    self:setTitleName(getLang(""))
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "GoldDigTreasure_face")
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 204, true)
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = self.m_glory6_strengthen_v2 and "ccbi/Glory6StrengthenPopupView_v2025.ccbi" or "ccbi/Glory6StrengthenPopupView.ccbi"
    self.m_bIsPad = m_bIsPad
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
       --MyPrint("Glory6StrengthenPopupView_v2025 loadccb error")
        return false
    end

    if self.m_bIsPad then
        nodeccb:setScale(2)
    end
    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    nodeccb:registerScriptHandler(onNodeEvent)

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

       --MyPrint("Glory6StrengthenPopupView_v2025:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

    self.m_nowStrenResourceId = Glory6Manager.strenItemId
    self.m_armyId = armyId
    self.m_origonSkillId = origonSkillId
    -- dump(Glory6Manager.armyData,"cjy Glory6Manager.armyData "..origonSkillId)
    self.m_nowSkillId = Glory6Manager.armyData[self.m_origonSkillId].nowSkillId
    self.nowUseTransferToolNum = Glory6Manager.transferItemUse

    self.m_nowLevel = tonumber(Glory6Manager.armyData[self.m_origonSkillId].level)
    self.m_preLevel = self.m_nowLevel
    self.m_preScaleX = 0
    self.m_nowScaleX = 0
    self.m_isProgressing = false
    self:initUI()
    self:initActivityNode()
    return true
end

function Glory6StrengthenPopupView_v2025:initActivityNode()
    self.m_activityNode:setVisible(false)
    if self.isTransfer then
        return
    end
    local act_id = GeocentricTreasureMgr:getActId()
    if GeocentricTreasureMgr:isOpen() and not isCrossServerNow() --then
    and ActivityController.getInstance():isActivityOpenWithTime(act_id) then
        local pageInfo = ActivityController:call("getActPageInfo", GeocentricTreasureMgr:getActivityPageId())
        if pageInfo then
            self.m_activityNode:setVisible(true)
            local pageEndTime = pageInfo:call("getEndTime")
            local sequence = cc.Sequence:create(utils.getDelayAction( 0.1, function (  )
                if not GeocentricTreasureMgr:isTaskTimeEnd() then
                    local _,actEndTime = ActivityController.getInstance():isActivityOpenWithTime(act_id)
                    if actEndTime > 0 then
                        self.m_timeLabel:setString(CC_SECTOA(actEndTime))
                    end
                else
                    local leftTime = pageEndTime - getTimeStamp()
                    if leftTime > 0 then
                        -- local str = table.concat({getLang("107516"), ':', CC_SECTOA(leftTime)})
                        local str = getLang('105801')   -- 105801=活动已结束
                        self.m_timeLabel:setString(str)
                    else
                        self.m_activityNode:stopAllActions()
                        self.m_activityNode:setVisible(false)
                    end
                end
            end ))
            local action = cc.RepeatForever:create(sequence)
            self.m_activityNode:runAction(action)
            self:onDotChange()
        end
    end
end

function Glory6StrengthenPopupView_v2025:onDotChange( )
    local redDotNode = self:makeRedDot()
    local hasDot = KpiRedDotMgr:hasDot(GeocentricTreasureMgr:getActId())
    redDotNode:setVisible(not not hasDot)
    local tn = GeocentricTreasureMgr:getRedDotCount()
    if tn > 0 then
        self.m_redDotLabel:setString(tostring(tn))
    end
end

function Glory6StrengthenPopupView_v2025:makeRedDot(  )
	if self.m_redDotNode then
		return self.m_redDotNode
	end
	self.m_redDotNode = cc.Node:create()
	self.m_redDotNode:setPosition(cc.p(25, 25))
	self.m_activityNode:addChild(self.m_redDotNode, 1)
	local redDotSprite = CCLoadSprite:call("createSprite", "mail_unread_Icon.png")
	redDotSprite:setScale(0.6)
	self.m_redDotNode:addChild(redDotSprite)
	self.m_redDotLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0, 0))
	self.m_redDotNode:addChild(self.m_redDotLabel)
	self.m_redDotNode:setVisible(false)
    return self.m_redDotNode
end

function Glory6StrengthenPopupView_v2025:onGotoActivity()
    PopupViewController:call("removeAllPopupView")
    GeocentricTreasureMgr:showView()
end

function Glory6StrengthenPopupView_v2025:initUI()
    local skillPicName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_nowSkillId),"icon")..".png"
    if skillPicName then
        self.node_skillIcon:addChild(CCLoadSprite:createSprite(skillPicName))
        self.node_skillIcon:setScale(1.25)
    end
    self.maxSpr = CCLoadSprite:createSprite("TxtMax.png")
    self.maxSpr:setPositionY(-self.maxSpr:getContentSize().height)
    self.node_skillIcon:addChild(self.maxSpr)
    self.maxSpr:setVisible(false)
   
    local skillName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_nowSkillId),"name")
    self.txt_skillName:setString(getLang(skillName))
    self.node_resourceIcon:removeAllChildren()
    if self.isTransfer then
        self.m_expToolNode:setVisible(false)      
        self.txt_strenthBtn:setString(getLang("101725"))
        self.txt_strenthBtn:setPositionY(-40)
        self.m_nameLabel:setString(getLang("101725"))
        self.txt_strenTips:setString(getLang("101728"))     
        local itemId = 213759 --转化技能道具id
        local resourceName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemId), "icon")..".png"

        if resourceName then
            local iconSpr = CCLoadSprite:call("createSprite", resourceName)
            iconSpr:setScale(.55)
            self.node_resourceIcon:addChild(iconSpr)
        end
         
    else
        if CCCommonUtilsForLua:isFunOpenByKey("glory6_strengthen_expMethod") then        
            self.m_expToolNode:setVisible(true)
        end
        self.txt_strenthBtn:setString(getLang("5000030"))
        self.m_nameLabel:setString(getLang("5000030"))
        if Glory6Manager.blessCount > 0 then
            self.txt_strenTips:setString(getLang("572013")) -- 572013=当前无祷告效果
        else
            self.txt_strenTips:setString(getLang("572014")) -- 572014=祷告次数用完，明日再来
        end
        local resourceName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_nowStrenResourceId),"icon")..".png"
        if resourceName then
            local iconSpr = CCLoadSprite:call("createSprite", resourceName)
            iconSpr:setScale(.55)
            self.node_resourceIcon:addChild(iconSpr)
        end
    end
    --pregress
    self.m_clipBarNode:removeAllChildren()
    self.m_clipNode = CCClipNode:call("create", 500, 60)
    self.m_clipNode = tolua.cast(self.m_clipNode, "cc.Node")
    self.m_clipNode:setAnchorPoint(ccp(0, 0))
    self.m_clipBarNode:addChild(self.m_clipNode)

    local bar = CCLoadSprite:call("createSprite", "Research_jingdutiao.png")
    bar:setAnchorPoint(ccp(0, 0))
    bar:setPosition(ccp(0, 0))
    bar:setScale(0.85,0.9)
    self.m_clipNode:addChild(bar)
    local bar1 = CCLoadSprite:call("createSprite", "Research_jingdutiao.png")
    bar1:setFlipX(true)
    bar1:setScale(0.85,0.9)
    bar1:setAnchorPoint(ccp(0, 0))
    bar1:setPosition(ccp(231, 0))
    self.m_clipNode:addChild(bar1)
    self.m_clipNode:setContentSize(cc.size( self.m_nowScaleX * pregressWidth, 60))
    self.node_particleProgress:setPositionX(self.m_clipBarNode:getPositionX() + self.m_nowScaleX * pregressWidth)
    self:createParticle("gloryProgress" , 2)
    if self.m_nowScaleX <= 0 then
        self.node_particleProgress:setVisible(false)
    end

    if self.m_glory6_strengthen_v2 then
        if self.m_blessEffect and self.m_btnLabel then
            self.m_blessEffect:setString(getLang("572005")) -- 572005=当前祷告效果
            self.m_btnLabel:setString(getLang("9711210")) -- 9711210=祷告
        end
    end
    self:refreshData()
end

function Glory6StrengthenPopupView_v2025:onTouchBegan(x, y)
    return true
end

function Glory6StrengthenPopupView_v2025:onTouchMoved(x, y)
end

function Glory6StrengthenPopupView_v2025:onTouchEnded(x, y)
    if touchInside(self.m_longNodeBg0, x, y) == false then
        self:closeView()
    end
end

function Glory6StrengthenPopupView_v2025:closeView()
    CCSafeNotificationCenter:postNotification("SoldierSkillCell:refresh")
    CCSafeNotificationCenter:postNotification("msg_update_army_data")
    self = tolua.cast(self, "PopupBaseView")
    self:call("closeSelf")
end

function Glory6StrengthenPopupView_v2025:onEnter()
    local function onRefresh( ref )
        local params = tolua.cast(ref, "CCDictionary")
        local tbl = dictToLuaTable(params)
        -- dump(tbl,"hxq Glory6StrengthenPopupView_v2025 ( tbl ) ")
        -- dump(tbl.count,"hxq Glory6StrengthenPopupView_v2025 tbl.count is ")

        if self.isTransfer then

            local table = {}
            table[1] = tbl.sourceArmySkill
            table[2] = tbl.targetArmySkill
            Glory6Manager.RefreshArmyData( table ,nil)
        else
            Glory6Manager.RefreshArmyData( tbl ,tbl.count)
        end

        
        CCSafeNotificationCenter:postNotification("Glory6_strengthen_ChangeData")
        self:refreshData()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "Glory6_strengthen_make")
    self:onEnterFrame()

    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        self:onEnterFrame()
    end, 0.1, false))

    local close = function ( )
        self:closeView()
    end
    local handler2 = t:registerHandler(close)
    CCSafeNotificationCenter:registerScriptObserver(self,handler2,"Glory6_transfer_close")

    if self.m_glory6_strengthen_v2 then
        self:updateBlessBuffInfo()
        registerScriptObserver(self, self.updateBlessBuffInfo, "Glory6_strengthen_info")
        registerScriptObserver(self, self.updateBlessBuffInfo, "Glory6_strengthen_ChangeData")
        registerScriptObserver(self, self.updateBlessBuffInfo, "Glory6_strengthen_bless")
    end

    GeocentricTreasureMgr:getRedDotCountEvent():add(self.onDotChange,self)
end

function Glory6StrengthenPopupView_v2025:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_strengthen_make")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_transfer_close")
    
    if self.m_glory6_strengthen_v2 then
        unregisterScriptObserver(self, "Glory6_strengthen_info")
        unregisterScriptObserver(self, "Glory6_strengthen_ChangeData")
        unregisterScriptObserver(self, "Glory6_strengthen_bless")
    end

    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    GeocentricTreasureMgr:getRedDotCountEvent():remove(self.onDotChange,self)
end

function Glory6StrengthenPopupView_v2025:onEnterFrame( dt )
    if self.m_isProgressing then
        self.m_clipNode:setContentSize(cc.size(self.m_preScaleX * pregressWidth , 60))
        self.node_particleProgress:setPositionX(self.m_clipBarNode:getPositionX() + self.m_preScaleX * pregressWidth)
        self.m_preScaleX = 0.05 + self.m_preScaleX
        if self.m_preScaleX > self.m_nowScaleX and self.m_preLevel == self.m_nowLevel then
            self.m_preScaleX = self.m_nowScaleX 
            self.m_isProgressing = false
        elseif self.m_preScaleX > 1.05 and self.m_preLevel ~= self.m_nowLevel then
            self.m_preScaleX = 0
            self.m_preLevel = self.m_nowLevel
            self.node_particleProgress:setVisible(false)
        end
        --粒子
        if self.m_nowScaleX > 0 and not self.node_particleProgress:isVisible() then
            self.node_particleProgress:setVisible(true)
        end
        if self.m_clipNode:getContentSize().width >= pregressWidth then
            self:createParticle("gloryCircle" , 1)--chest_
        end
    end
end
function Glory6StrengthenPopupView_v2025:refreshData()
    self.m_nowSkillList = Glory6Manager.armyData[self.m_origonSkillId]

    dump( self.m_nowSkillList,"Glory6StrengthenPopupView_v2025---m_nowSkillList")

    local nowLevel = self.m_nowSkillList.level
    local nextLevel = self.m_nowSkillList.nextLevel
    local nowSkillId = self.m_nowSkillList.nowSkillId
    local nextSkillId = self.m_nowSkillList.nextSkillId
    local effectLv = self.m_nowSkillList.effectLv
    local showEffect = self.m_nowSkillList.showEffect
    if self.isTransfer then effectLv = 0 end
    local nowExp = self.m_nowSkillList.exp
    local expAdd = CCCommonUtilsForLua:getPropById(nowSkillId,"exp_add")

    --hxq nowUseResourceNum 转化使用道具数量固定 id=213759. num = item k9
    local nowUseResourceNum = CCCommonUtilsForLua:getPropById(nowSkillId,"item") + Glory6Manager.getTodayStrenCount() * Glory6Manager.strenAddK2
    self.bnt_strenth:setEnabled(true)
    self.txt_nowLevel:setString(getLang("121995",nowLevel))
    self.txt_nextLevel:setString(getLang("121996",nextLevel))
    self.txt_level:setString("Lv." .. nowLevel)
    if effectLv > 0 then
        local nowStr = nowLevel .. " +" .. effectLv
        self.txt_nowLevel:setString(getLang("121995", nowStr))
        self.txt_level:setString("Lv." .. nowStr)
        if Glory6Manager.getStrenType(nowSkillId) == StrenType.normal then
            local nextStr = nextLevel .. " +" .. effectLv
            self.txt_nextLevel:setString(getLang("121996", nextStr))
        else
            local nextStr = nowLevel .. " +" .. (effectLv + 1)
            self.txt_nextLevel:setString(getLang("121996", nextStr))
        end

        self.m_effectTxt:setString(getLang("9711814", nowLevel))
    end
    if self.m_nowLevel ~= tonumber(nowLevel) then
        self.m_preLevel = self.m_nowLevel
        self.m_nowLevel = tonumber(nowLevel)
        local big = cc.ScaleTo:create(0.1, 2)
        local origon = cc.ScaleTo:create(0.2, 1)
        self.txt_level:runAction(cc.Sequence:create(big, origon))
    end

    local showNowSkillId = atoi(nowSkillId) + effectLv
    local showNextSkillId = atoi(nextSkillId) + effectLv
    self.m_nowSkillDescTbl = string.split(CCCommonUtilsForLua:call("getPropById",tostring(showNowSkillId),"desc"),"|")
    self.m_nowSkillDescNumTbl = string.split(CCCommonUtilsForLua:call("getPropById",tostring(showNowSkillId),"num"),"|")
    self.m_nextSkillDescTbl = string.split(CCCommonUtilsForLua:call("getPropById",tostring(showNextSkillId),"desc"),"|")
    self.m_nextSkillDescNumTbl = string.split(CCCommonUtilsForLua:call("getPropById",tostring(showNextSkillId),"num"),"|")
    -- dump(self.m_nowSkillDescTbl,"cjy self.m_nowSkillDescTbl")
    -- dump(self.m_nowSkillDescNumTbl,"cjy self.m_nowSkillDescNumTbl")

-- StrenType = 
-- {
--     normal = 1, -- 正常状态
--     tempMax = 2, -- 达到建筑限制上限
--     TopMax = 3, -- 达到配置上限
-- }
    -- MyPrint("cjy nowLevelttttt " , Glory6Manager.getStrenType(nowLevel) , StrenType.topMax)
    self.txt_strenthMaxBtn:setVisible(fasle)
   
    self.maxSpr:setVisible(false)
    if Glory6Manager.getStrenType(nowSkillId) == StrenType.TopMax then
        -- self.bnt_strenth:setEnabled(false)
        -- nowLevel = self.m_nowSkillList.preLevel
        -- nextLevel = self.m_nowSkillList.level
        -- nowSkillId = self.m_nowSkillList.preSkillId
        -- nextSkillId = self.m_nowSkillList.nowSkillId
        nowExp = tonumber(CCCommonUtilsForLua:call("getPropById",tostring(nowSkillId),"exp"))
        -- expAdd = 0
        -- nowUseResourceNum = 0
        -- self.txt_nowLevel:setString("")
        if effectLv == 0 then
            self.txt_nextLevel:setString("")      
        end
    end

    if self.isTransfer then
        self.txt_strenthResourceNum:setVisible(false)
        self.txt_strenthBtn:setPositionY(-85)
    else
        self.txt_strenthResourceNum:setString(getLang("5000102",expAdd))
        self.txt_strenthBtn:setPositionY(-75)
    end
  
    self.m_AllExp = tonumber(CCCommonUtilsForLua:call("getPropById",tostring(nowSkillId),"exp"))--升级经验要求
    MyPrint("cjy m_nowSkillId m_AllExp",self.m_AllExp )

    if self.m_AllExp ~= 0 and nowExp then
        local nowScaleX = nowExp / self.m_AllExp
        self.m_preScaleX = self.m_nowScaleX
        self.m_nowScaleX = nowScaleX
      
        self.txt_skillExpProgress:setString(nowExp.."/"..self.m_AllExp)
        if self.m_nowScaleX ~= self.m_preScaleX then
            self.m_isProgressing = true
        end
    end
-- 道具消耗数=K2+（X-1）*K3
-- 增加的经验值数量=k4+(X-1)*K5

                    -- Glory6Manager.strenItemId = tonumber(glory6Data.k1) --强化道具id
                    -- Glory6Manager.strenCost = tonumber(glory6Data.k2) --基础花费
                    -- Glory6Manager.strenAddK2 = tonumber(glory6Data.k3) --k2增加值
                    -- Glory6Manager.strenExp = tonumber(glory6Data.k4) --基础经验
                    -- Glory6Manager.strenAddK4 = tonumber(glory6Data.k5) --k4增加值

                    -- strenCost + (todayStrenCount - 1) * strenAddK2
                    -- strenExp + (todayStrenCount - 1) * strenAddK4
                    -- x+（count-1)*Glory6Manager.strenAddK2
    local itemId = 213759 --转化技能道具id                    
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_nowStrenResourceId))
    local toolInfo2 = ToolController:call("getToolInfoByIdForLua", itemId)
    local toolNum
    if self.isTransfer then
        if toolInfo2 == nil then
            dump("error TransferToolInfo is nil")
        else
            toolNum = toolInfo2:call("getCNT")
            nowUseResourceNum = self.nowUseTransferToolNum
        end
    else
        if toolInfo == nil then
            MyPrint("HeroResetTalentCmd refresh fragmenttitem count fail with itemId ")
        else
            toolNum = toolInfo:call("getCNT")
        end
    end
    local hyperText = "<s 20><c fbecb3ff>"..CC_ITOA_2K(toolNum).."/"..CC_CMDITOA(nowUseResourceNum)
    if ( tonumber(nowUseResourceNum) > tonumber(toolNum) )then
        hyperText = "<s 20><c d52b2bff>"..CC_ITOA_2K(toolNum).."/".."<c ff0000ff>"..CC_CMDITOA(nowUseResourceNum)
   end

    local reduceCount = atoi(Glory6Manager.reduceCount)
    local reduceNum = atoi(Glory6Manager.reduceNum)
    local blessBuffId = Glory6Manager.blessBuffId
    local blessBuffValue = Glory6Manager.blessBuffValue or 0

    if not self.isTransfer then
        if blessBuffValue > 0 then
            local dialog = CCCommonUtilsForLua:getPropByIdGroup("intensify_pray_type",blessBuffId,"dialog_id")
            self.txt_strenTips:setString(getLang(dialog,blessBuffValue))
            if not self.m_glory6_strengthen_v2 then
                self.txt_strenTips:setPositionY(77.0)
                self.txt_reduceTips:setPositionY(20)
            end
            self.txt_strenTips:setColor(cc.c3b(0,210,10))
        else
            self.txt_strenTips:setColor(cc.c3b(147,147,147))
            if Glory6Manager.blessCount > 0 then
                self.txt_strenTips:setString(getLang("572013")) -- 572013=当前无祷告效果
            else
                self.txt_strenTips:setString(getLang("572014")) -- 572014=祷告次数用完，明日再来
            end
            if not self.m_glory6_strengthen_v2 then
                self.txt_strenTips:setPositionY(20)
                self.txt_reduceTips:setPositionY(77.0)
            end
        end
    end

    if CCCommonUtilsForLua:isFunOpenByKey("monthlypack_level") then
        local power = MonthCardController.getInstance():getMonthPower()
        if atoi(power.level) >= 6 and reduceCount > 0 then
            self.txt_reduceTips:setString(getLang("350128", tostring(reduceCount)))
        else
            -- 5000101=提示：每天会重置骑士纹章消耗，月卡享受每日前10次纹章消耗减少
            self.txt_reduceTips:setString(getLang("5000101"))
        end
        self.txt_reduceTips:setVisible(not self.isTransfer)
    else
        reduceCount = 0
    end
    
    if reduceCount > 0 and not self.isTransfer then
        local temp = nowUseResourceNum
        nowUseResourceNum = nowUseResourceNum - reduceNum
        nowUseResourceNum = nowUseResourceNum > 0 and nowUseResourceNum or 0
        
        local toolLabel = cc.Label:createWithSystemFont(CC_ITOA_2K(toolNum) .. " / ", "Helvetica", 18, cc.size(0.0,0))
        toolLabel:setColor(cc.c3b(251, 236, 179))
        toolLabel:setAnchorPoint(cc.p(1, 0.5))
        toolLabel:setPosition(90, 10)

        local width = toolLabel:getContentSize().width
        local useLabel = cc.Label:createWithSystemFont(CC_CMDITOA(temp), "Helvetica", 18, cc.size(0.0,0))
        useLabel:setColor(cc.c3b(251, 236, 179))
        useLabel:setPositionX(width)
        useLabel:setAnchorPoint(cc.p(0, 0.5))
        useLabel:setPosition(90, 10)

        self.node_itemNum:removeAllChildren()
        self.node_itemNum:addChild(toolLabel)
        self.node_itemNum:addChild(useLabel)
       
        if ( tonumber(nowUseResourceNum) > tonumber(toolNum) )then
            toolLabel:setColor(cc.c3b(213, 43, 43))
    
        end 
        setLabelReduce(useLabel, 1, CC_CMDITOA(nowUseResourceNum), true)
    else
        local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(self.node_itemNum:getContentSize().width,0),true)
        dateLabel:setAnchorPoint(cc.p(0,0))
        self.node_itemNum:removeAllChildren()
        self.node_itemNum:addChild(dateLabel)

        local function onRegisterHyper() self:onClickInfo() end
        local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
        dateLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
    end

    if self.m_nowSkillDescTbl and #self.m_nowSkillDescTbl > 0 and self.m_nowSkillDescNumTbl and #self.m_nowSkillDescNumTbl == #self.m_nowSkillDescTbl then
        local scrollView = cc.ScrollView:create()
        if scrollView ~= nil then
            scrollView:setViewSize(self.node_nowSkillProperty:getContentSize())
            scrollView:setPosition(cc.p(0,0))
            scrollView:setScale(1.0)
            scrollView:ignoreAnchorPointForPosition(true)
            scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

            local cH = self.node_nowSkillProperty:getContentSize().height
            local height = 0
            local mainNode = cc.Node:create();
            for i=1,#self.m_nowSkillDescTbl do
                local tempNumTbl = string.split(self.m_nowSkillDescNumTbl[i],";")--0;0;0
                -- dump(tempNumTbl,"cjy tempNumTbl")
                if tonumber(tempNumTbl[1]) ~= 0 then
                    local txt_skillDesc = ""
                    if #tempNumTbl == 1 then
                        txt_skillDesc = getLang(self.m_nowSkillDescTbl[i],tempNumTbl[1])
                    elseif #tempNumTbl == 2 then 
                        txt_skillDesc = getLang(self.m_nowSkillDescTbl[i],tempNumTbl[1],tempNumTbl[2])
                    elseif #tempNumTbl == 3 then 
                        txt_skillDesc = getLang(self.m_nowSkillDescTbl[i],tempNumTbl[1],tempNumTbl[2],tempNumTbl[3])
                    end
                    local cell = self:addLabel(txt_skillDesc,18,cc.c3b(188,188,188),self.node_nowSkillProperty:getContentSize().width - cellWidthSide)
                    if cell then
                        mainNode:addChild(cell)
                        height = height + cellHeight + cell:getContentSize().height
                        cell:setPosition(cc.p(0, 0 - height))
                    end
                end
            end

            scrollView:addChild(mainNode);
            mainNode:setPosition(cc.p(0, height))
            scrollView:setContentSize(CCSize(self.node_nowSkillProperty:getContentSize().width,height))
            scrollView:setContentOffset(CCPoint(0, cH - height))
            self.node_nowSkillProperty:removeAllChildren()
            self.node_nowSkillProperty:addChild(scrollView);
        end
        
        self.node_nextSkillProperty:removeAllChildren()
        self.txt_nextProperty2:setString(getLang(""))
        if Glory6Manager.getStrenType(nowSkillId) == StrenType.TopMax and showEffect == false then
            self.txt_nextProperty2:setString(getLang("5000108"))
        else
            local scrollView1 = cc.ScrollView:create()
            if scrollView1 ~= nil then
                scrollView1:setViewSize(self.node_nextSkillProperty:getContentSize())
                scrollView1:setPosition(cc.p(0,0))
                scrollView1:setScale(1.0)
                scrollView1:ignoreAnchorPointForPosition(true)
                scrollView1:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

                local cH = self.node_nextSkillProperty:getContentSize().height
                local height = 0
                local mainNode = cc.Node:create();
                for i=1,#self.m_nextSkillDescNumTbl do
                    local tempNumTbl = string.split(self.m_nextSkillDescNumTbl[i],";")--0;0;0
                    -- dump(tempNumTbl,"cjy tempNumTbl")
                    if tonumber(tempNumTbl[1]) ~= 0 then
                        local txt_skillDesc = ""
                        if #tempNumTbl == 1 then
                            txt_skillDesc = getLang(self.m_nextSkillDescTbl[i],tempNumTbl[1])
                        elseif #tempNumTbl == 2 then 
                            txt_skillDesc = getLang(self.m_nextSkillDescTbl[i],tempNumTbl[1],tempNumTbl[2])
                        elseif #tempNumTbl == 3 then 
                            txt_skillDesc = getLang(self.m_nextSkillDescTbl[i],tempNumTbl[1],tempNumTbl[2],tempNumTbl[3])
                        end

                        local cell = self:addLabel(txt_skillDesc,18,cc.c3b(188,188,188),self.node_nextSkillProperty:getContentSize().width - cellWidthSide)
                        if cell then
                            mainNode:addChild(cell)
                            height = height + cellHeight + cell:getContentSize().height
                            cell:setPosition(cc.p(0, 0 - height))
                        end
                    end
                end

                scrollView1:addChild(mainNode);
                mainNode:setPosition(cc.p(0, height))
                scrollView1:setContentSize(CCSize(self.node_nextSkillProperty:getContentSize().width,height))
                scrollView1:setContentOffset(CCPoint(0, cH - height))
                self.node_nextSkillProperty:addChild(scrollView1);
            end
        end
    end

    --强化最大等级
    if Glory6Manager.getStrenType(nowSkillId) == StrenType.TopMax then
       
    --最大等级显示  max
        self.txt_skillExpProgress:setString("max")
        self.bnt_strenth:setEnabled(fasle)
        self.txt_strenthMaxBtn:setVisible(true)
        self.txt_strenthMaxBtn:setString(getLang('101752'))
        --头像最大等级
        self.txt_strenthBtn:setVisible(false)
        self.txt_strenthResourceNum:setVisible(false)
     
        self.maxSpr:setVisible(true)
    end
end

function Glory6StrengthenPopupView_v2025:createParticle( name , tag)
    if tag == 1 then
        self.node_particle:removeAllChildren(true)
        for i=1,3 do
            local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/"..name.."_"..i)--gloryCircle_1
            if nil ~= particle1 then
                self.node_particle:addChild(particle1)
                particle1:setPosition(CCPoint(0, 0))
                particle1:setScale(3)
            end
        end
    elseif tag == 2 then
        self.node_particleProgress:removeAllChildren(true)
        for i=1,2 do
            local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/"..name)--gloryProgress
            if nil ~= particle1 then
                self.node_particleProgress:addChild(particle1)
                particle1:setPosition(CCPoint(0, 0))
            end
        end
    end
end
function Glory6StrengthenPopupView_v2025:onClickInfo(  )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    if self.isTransfer then
        -- PopupViewController:addPopupView(ItemGetMethodView:create(self.m_nowStrenResourceId))
    else
        PopupViewController:addPopupView(ItemGetMethodView:create(self.m_nowStrenResourceId))
    end
    
end
function Glory6StrengthenPopupView_v2025:addLabel(labelText,fontSize,color3b,labelWidth)
    local label = cc.Label:createWithSystemFont(labelText, "Helvetica", fontSize)
    label:setDimensions(labelWidth, 0)
    label:setColor(color3b)
    label:setAnchorPoint(0,0)
    return label
end

function Glory6StrengthenPopupView_v2025:onClickSrenth(  )
    if self.m_isProgressing then
        self.m_isProgressing = false
        self.m_preScaleX = self.m_nowScaleX
        if self.m_nowScaleX == 0 then
            self.m_preScaleX = 1
            self.m_isProgressing = true
        end
        self.m_clipNode:setContentSize(cc.size( self.m_preScaleX * pregressWidth, 60))
        self.node_particleProgress:setPositionX(self.m_clipBarNode:getPositionX() + self.m_preScaleX * pregressWidth)
    end
    if Glory6Manager.getStrenType(self.m_nowSkillList.nowSkillId) == StrenType.TopMax then
        LuaController:flyHint("", "", getLang("5000093"))
    elseif Glory6Manager.getStrenType(self.m_nowSkillList.nowSkillId) == StrenType.tempMax and not self.isTransfer then
        LuaController:flyHint("", "", getLang("5000094"))
    else
        if self.isTransfer then
            --addview
            local view = Drequire("game.Glory6.Glory6SkillTransferSelectView"):create(self.m_origonSkillId,self.m_armyId)
            PopupViewController:call("addPopupView", view)
        else
            local cmd = Glory6StrengthenMakeCmd.create(tostring(self.m_nowSkillList.uuid))
            cmd:send()
        end       
    end
end

function Glory6StrengthenPopupView_v2025:onClickAddResource()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local toolId = self.m_nowStrenResourceId 
    if self.isTransfer then
       toolId = 213759
    end
    local view = ItemGetMethodView:create(toolId)
    PopupViewController:call("addPopupView", view)
end

--使用强化经验道具
function Glory6StrengthenPopupView_v2025:onClickUseExpItem()    
    local view = Drequire("game.Glory6.Glory6StrengthenExpGoodsView"):create(self.m_armyId,self.m_origonSkillId)
    if view then
        PopupViewController:addPopupInView(view)
    end
    self:closeView()
end

function Glory6StrengthenPopupView_v2025:onClickBless( )
	--9711235
    local function confirm()
		Drequire("game.Glory6.Glory6NewArmyCommand"):reqChangeBlessBuff()
		self.m_blessBtn:setEnabled(false)
    end
    
	if Glory6Manager.blessBuffValue and Glory6Manager.blessBuffValue > 0 then
		YesNoDialog:show(getLang("9711235"), confirm)
	else
		confirm()
	end
end

function Glory6StrengthenPopupView_v2025:updateBlessBuffInfo()
    if not self.m_glory6_strengthen_v2 then
        return
    end

	local FontColorType = {
		[1]=cc.c3b(255,255,255),--白
		[2]=cc.c3b(132,233,170),--绿
		[3]=cc.c3b(61,164,198),--蓝
		[4]=cc.c3b(156,100,174),--紫
		[5]=cc.c3b(208,124,68),--橙
		[6]=cc.c3b(236,220,170),--金
    }
    
    local reduceCount = atoi(Glory6Manager.reduceCount)
    local reduceNum = atoi(Glory6Manager.reduceNum)
    local blessBuffId = Glory6Manager.blessBuffId
    local blessBuffValue = Glory6Manager.blessBuffValue or 0

    if not self.isTransfer then
        if blessBuffValue > 0 then
            local dialog = CCCommonUtilsForLua:getPropByIdGroup("intensify_pray_type",blessBuffId,"dialog_id")
            self.txt_strenTips:setString(getLang(dialog,blessBuffValue))
            self.txt_strenTips:setColor(cc.c3b(0,210,10))
        else
            self.txt_strenTips:setColor(cc.c3b(147,147,147))
            if Glory6Manager.blessCount > 0 then
                self.txt_strenTips:setString(getLang("572013")) -- 572013=当前无祷告效果
            else
                self.txt_strenTips:setString(getLang("572014")) -- 572014=祷告次数用完，明日再来
            end
        end
    end

    if CCCommonUtilsForLua:isFunOpenByKey("monthlypack_level") then
        local power = MonthCardController.getInstance():getMonthPower()
        if atoi(power.level) >= 6 and reduceCount > 0 then
            self.txt_reduceTips:setString(getLang("350128", tostring(reduceCount)))
        else
            -- 5000101=提示：每天会重置骑士纹章消耗，月卡享受每日前10次纹章消耗减少
            self.txt_reduceTips:setString(getLang("5000101"))
        end
        self.txt_reduceTips:setVisible(not self.isTransfer)
    end

	--祝福数据
	if CCCommonUtilsForLua:isFunOpenByKey("glory6_strengthen_bless") then
		if Glory6Manager.blessCost then
			self.m_blessCost:setString(Glory6Manager.blessCost)
		end
		self.m_redPointSpr:setVisible(false)
        if Glory6Manager.blessCount then
            self.m_btnLabel:setString(
                string.join("", getLang("9711210"), Glory6Manager.blessCount, "/", Glory6Manager.blessTotal and tostring(Glory6Manager.blessTotal) or "10")
            ) -- 9711210=祷告
			if Glory6Manager.blessCount == 0 then
				self.m_blessBtn:setEnabled(false)
			else
				self.m_blessBtn:setEnabled(true)
			end
			if Glory6Manager.blessCount > 0 and Glory6Manager.blessCost == 0 then
				self.m_redPointSpr:setVisible(true)
			end
		end
	end
end


return Glory6StrengthenPopupView_v2025
