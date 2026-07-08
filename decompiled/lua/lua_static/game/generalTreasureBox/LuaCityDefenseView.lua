CityDefenseView = CityDefenseView or {}
ccb["CityDefenseView"] = CityDefenseView

require "game.generalTreasureBox.GeneralTreasureBoxController"

LuaCityDefenseView = class("LuaCityDefenseView",
    function()
        return PopupBaseView:create()
    end
)
LuaCityDefenseView.__index = LuaCityDefenseView

local PI = 3.1415926

local maxPlateNum = 12
local oneCircleDegree = 360
local oneCircleRadius = 260
local angle = 0
local waittime = 0

local PLATE_TURN_STEP_0 = 0
local PLATE_TURN_STEP_1 = 1
local PLATE_TURN_STEP_2 = 2
local PLATE_TURN_STEP_3 = 3
local PLATE_TURN_STEP_4 = 4
local PLATE_TURN_STEP_END = 5

local m_st = 0
local function touchInside(touchnode, x, y)
    if nil ~= touchnode:getParent() then
        local pos = touchnode:getParent():convertToNodeSpace(cc.p(x,y))
        local rect = touchnode:getBoundingBox()
        if cc.rectContainsPoint(rect,pos) == true then
            return true
        end
    end
    return false
end

function LuaCityDefenseView:create(dict)
	local view = LuaCityDefenseView.new()
	if view:initView(dict["itemId"]) == false then
		return false
	end

	PopupViewController:addPopupInView(view, false)


  	return true
end

function LuaCityDefenseView:initView(itemId)
	if self:init(true, 0) == false then
    	return false	
	end

	MyPrint("LuaCityDefenseView:initView : " .. itemId)
	self.itemId = itemId
	self:setHDPanelFlag(true)
    self:setTitleName(getLang("102206"))

	self.actionNode = CCNode:create()
	self:addChild(self.actionNode)
	
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 8, true)

	m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	-- self:onResolveCCBCCControlSelector()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/CityDefenseView.ccbi"
  	
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy,self)
  	-- local nodeccb = CCBReaderLoad(ccbiURL,proxy,CityDefenseView)
	if nodeccb == nil then
		Dprint("LuaCityDefenseView loadccb error")
		return false
	end
	-- self:onAssignCCBMemberVariable()
	local realSize = cc.Director:getInstance():getIFWinSize()
	local screenSize
	if m_bIsPad then
		screenSize = CCSize(realSize.width/2.4, realSize.height/2.4)
		nodeccb:setScale(2.4)
  		nodeccb:setPosition((realSize.width-640)*0.5, (realSize.height-852)*0.5)
  		nodeccb:setAnchorPoint(0.5, 0.5)
	else
		screenSize = CCSize(realSize.width, realSize.height)
  		nodeccb:setPosition(0, (realSize.height-852))
  		nodeccb:setAnchorPoint(0.5, 0.5)
	end
	self:setContentSize(realSize)

	local curSize = nodeccb:getContentSize()

	local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
	layer:setContentSize(realSize)
	self:addChild(layer)
  	self:addChild(nodeccb)
  	self.nodeccb = nodeccb
  	
	self.ccbNode = nodeccb
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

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
        -- touchif:setTouchEnabled(true)
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

        touchif:registerScriptTouchHandler(onTouch)
    end
    self:showParticle()
end

function LuaCityDefenseView:onEnter()
	self.m_entryId = self.actionNode:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 0.1, false)
    WorldBossController:call("StartGetAllBossInfo")
end

function LuaCityDefenseView:onExit()
	self.actionNode:getScheduler():unscheduleScriptEntry(self.m_entryId)

end

function LuaCityDefenseView:checkCCBNode(nodeName, nameType)
	if nil ~= CityDefenseView[nodeName] then
		self[nodeName] = tolua.cast(CityDefenseView[nodeName], nameType)
	end
	if nil == self[nodeName] then
		Dprint("LuaCityDefenseView "..nodeName.." error")
		return false
	end
end

function LuaCityDefenseView:checkCCBNode(nodeName, nameType)
	if nil ~= LuaCityDefenseView[nodeName] then
		self[nodeName] = tolua.cast(LuaCityDefenseView[nodeName], nameType)
	end
	if nil == self[nodeName] then
		Dprint("LuaCityDefenseView "..nodeName.." error")
		return false
	end
end

-- 获取ccb中变量
function LuaCityDefenseView:onAssignCCBMemberVariable()

	self:checkCCBNode("m_clickBtn_serial", "cc.ControlButton")
	self:checkCCBNode("m_clickBtn_Quick", "cc.Node")
	self:checkCCBNode("m_descKeyNum", "cc.Label")

	self:checkCCBNode("m_mainNode", "cc.Node")
	self:checkCCBNode("m_bNode", "cc.Node")
	self:checkCCBNode("m_fireNode1", "cc.Node")
	self:checkCCBNode("m_fireNode2", "cc.Node")
	self:checkCCBNode("m_middleNode", "cc.Node")
	self:checkCCBNode("m_smokeNode", "cc.Node")

	self:checkCCBNode("m_defLabel", "cc.Label")
	self:checkCCBNode("m_defMsgLabel", "cc.Label")
	self:checkCCBNode("m_fireLabel", "cc.Label")
	self:checkCCBNode("m_defbarLabel", "cc.Label")
	self:checkCCBNode("m_statusTxt", "cc.Label")
	self:checkCCBNode("m_statusDesc", "cc.Label")
	self:checkCCBNode("m_timeTxt", "cc.Label")
	self:checkCCBNode("m_timeDesc", "cc.Label")
	self:checkCCBNode("m_fuFeiBtnTxt", "cc.Label")
	self:checkCCBNode("m_fuFeiValue", "cc.Label")
	self:checkCCBNode("m_fullTip", "cc.Label")

	self:checkCCBNode("m_defBtn", "cc.ControlButton")
	self:checkCCBNode("m_fufeiBtn", "cc.ControlButton")

	self:checkCCBNode("m_buildBG", "cc.Scale9Sprite")
	self:checkCCBNode("m_defbar", "cc.Scale9Sprite")
	self:checkCCBNode("m_fullbar", "cc.Scale9Sprite")

end

-- 获取按钮消息
function LuaCityDefenseView:onResolveCCBCCControlSelector()

    LuaCityDefenseView.onClickAddDefense = function()
        self:onClickAddDefense()
    end 

    LuaCityDefenseView.onHelpClick = function()
        self:onHelpClick()
    end

    LuaCityDefenseView.onFuFeiClick = function()
        self:onFuFeiClick()
    end
end


function LuaCityDefenseView:onClickAddDefense()
	Dprint("cjy is onClickAddDefense")

	self.m_defBtn:setEnabled(false)
    self.m_defBtn:setColor(cc.c3b(166, 166, 166))
    
    -- local cmd = new AddDefenseCommand()
    -- cmd->setCallback(CCCallFuncO::create(this, callfuncO_selector(CityDefenseView::onUpdateDefenseCallback), NULL))
    -- cmd->sendAndRelease()
    -- GameController::getInstance()->showWaitInterface()
	
end
function LuaCityDefenseView:onHelpClick()	
	
end
function LuaCityDefenseView:onFuFeiClick()
	
end

function LuaCityDefenseView:onEnterFrame(dt)

-- 现在是根据人物状态直接获取城墙燃烧值
    local effect = CCCommonUtils:call("getEffectValueByNum",122) * 1.0 / 100
    local fireRate = 0
    
    --根据服务器类型判断燃烧速率
    if (GlobalData:call("shared"):getProperty("serverType")==SERVER_DRAGON_BATTLE) then
        fireRate = 99 -- cjytest 99 --cjytest ActivityController::getInstance()->wa_fire_k1
    elseif (GlobalData:call("shared"):getProperty("serverType")==SERVER_BATTLE_FIELD) then
        fireRate = GlobalData:call("shared"):getProperty("wb_fire_k1")
    elseif (GlobalData:call("shared"):getProperty("cityTileCountry") == NEUTRALLY) then
        fireRate = 99 -- cjytest 99 -- cjytest GlobalData::shared()->worldConfig.fire[2]
    else
        if(WorldBossController:call("checkIsInBigBossScale")
           and WorldBossController:call("getInstance"):getProperty("m_bigBossInfo").m_BossState == 1)
        then
            fireRate = WorldBossController:call("getInstance"):getProperty("m_bigBossInfo").m_BossCitySpeed
            if fireRate == 0 then
                fireRate = 99 -- cjytest GlobalData::shared()->worldConfig.fire[0]*(1+effect)
            end
        elseif (WorldBossController:call("checkIsInbossScale")
                 and WorldBossController:call("getInstance"):getProperty("m_bossInfo").m_BossState == 1) then
        
            fireRate = WorldBossController:call("getInstance"):getProperty("m_bossInfo").m_BossCitySpeed
            if(fireRate == 0) then
                fireRate = 99 -- cjytest GlobalData::shared()->worldConfig.fire[0]*(1+effect)
            end
        
        else 
            fireRate = 99 -- cjytest GlobalData::shared()->worldConfig.fire[0]*(1+effect)
        end
    end
    
    --计算时间
    local now = WorldController:call("getTime")
    local fix = 0--损失了多少
    if (GlobalData:call("shared"):getProperty("cityStartFireStamp") < GlobalData:call("shared"):getProperty("cityFireStamp")) then
        local start = math.min(now, GlobalData:call("shared"):getProperty("cityFireStamp"))
        local duration = start - GlobalData:call("shared"):getProperty("cityStartFireStamp")
        fix = (duration * fireRate / 3600000.0)--燃烧速率200
    end
    
    local lastUpdate = GlobalData:call("shared"):getProperty("cityLastUpdateDefenseStamp")--上次修理时间
    local delay = GlobalData:call("shared"):getProperty("cityUpdateDefenseDelayMin") * 60000.0
    if (now > lastUpdate + delay) then   --当未点击增加城防值时，提示增加城防值
       self.m_defBtn:setEnabled(true)
       self.m_defBtn:setColor(ccWHITE)
       self.m_fireLabel:setString(getLang("102339"))  --增加城防值
        local temp = tostring(99) -- cjytest GlobalData::shared()->worldConfig.fire1[2])
       self.m_defLabel:setString(temp)
        CCCommonUtils:call("setButtonTitle",self.m_defBtn,"") 
    else       --点击了增加城防值，提示下次再次增加城防值需要的冷却时间
       self.m_defBtn:setEnabled(false)
       self.m_defBtn:setColor(cc.c3b(166, 166, 166))
        local tmpTime = ((lastUpdate + delay)-now)/1000
        -- CCCommonUtils:call("setButtonTitle",m_defBtn, CC_SECTOA(tmpTime))--cjytest
        CCCommonUtils:call("setButtonTitle",self.m_defBtn, tostring(tmpTime))
       self.m_fireLabel:setString("")
       self.m_defLabel:setString("")
    end
    
    --判断城堡是否有损伤
    local cityDefMax =  CCCommonUtils:call("getEffectValueByNum",125) -- cjytest+ GlobalData::shared()->imperialInfo[FUN_BUILD_WALL_ID].para2 --cjytest
    --local cityDefFix = GlobalData:call("shared"):getProperty("cityDefenseVal") - fix
    local cityDefFix = GlobalData:call("shared"):getProperty("cityDefenseVal") - fix   --初始剩余的防御值
    if(now >= GlobalData:call("shared"):getProperty("cityFireStamp")) then
        cityDefFix = GlobalData:call("shared"):getProperty("cityDefenseVal")
    end

    cityDefFix = 10000
    cityDefMax = 20000--cjytest

    m_cityDefenseVal = cityDefFix
    m_fufeiBtn:setEnabled(false)
    m_middleNode:setVisible(false)
    if (cityDefFix >= cityDefMax) then
       self:changeST(0)
        m_fullbar:setVisible(true)
       self.m_defBtn:setVisible(false)
       self.m_defBtn:setEnabled(false)
       self.m_defBtn:setColor(cc.c3b(166, 166, 166))
        m_defMsgLabel:setString("")
        m_fullTip:setString(getLang("102331"))   --目前没有人攻击你的城堡，你的城堡完好无损
       self.m_defLabel:setVisible(true)
    else   --城堡有损伤
       self.m_defBtn:setVisible(true)
        m_middleNode:setVisible(true)
        m_fullbar:setVisible(false)
        m_fullTip:setString("")
        if (now < GlobalData:call("shared"):getProperty("cityFireStamp")) then  --城堡还在燃烧
           self:changeST(1)
            m_fufeiBtn:setEnabled(true)
            m_defMsgLabel:setString(getLang("102332"))
            
            local dt = (GlobalData:call("shared"):getProperty("cityFireStamp")-now)/1000
            local timestr = ""
            local timedt = 0
            if(dt>=24*60*60) then   --一天
                timedt =dt/(24*60*60)
                timestr = tostring(timedt)
                timestr.append(getLang("105592"))
            elseif(dt>=60*60) then   --1小时
                timedt =dt/(60*60)
                timestr = tostring(timedt)
                timestr.append(getLang("105591"))
            elseif(dt>=60) then     --大于1分钟
                timedt =dt/60
                timestr = tostring(timedt)
                timestr.append(getLang("105590"))  --分钟
            else
                timestr ="1"
                timestr.append(getLang("105590"))
            end
        
            local str = getLang("102335")
            m_statusTxt:setString(getLang("102335"))
            local temp = ""
            local per = 0
        
            -- 102337=将失去：\n{0} 城防值/{1}秒
            if (effect > 0.001 or effect < -0.001) then
                if (GlobalData:call("shared"):getProperty("serverType")==SERVER_DRAGON_BATTLE) then
                    local rate = 99 --cjytest ActivityController::getInstance()->wa_fire_k1
                    local perRate = rate/3600
                    temp = getLang("102337",tostring(perRate),"1")
                elseif (GlobalData:call("shared"):getProperty("serverType")==SERVER_BATTLE_FIELD) then
                    local rate = GlobalData:call("shared"):getProperty("wb_fire_k1")
                    local perRate = rate/3600
                    temp = getLang("102337",tostring(perRate),"1")
                elseif (GlobalData:call("shared"):getProperty("cityTileCountry") == NEUTRALLY) then
                    per = 99 -- cjytest GlobalData::shared()->worldConfig.fire[2]/(99 -- cjytest GlobalData::shared()->worldConfig.fire1[0]*60*2*effect)
                    temp = getLang("102337",tostring(per),"1")
                else
                    if(WorldBossController:call("checkIsInBigBossScale")
                       and WorldBossController:call("getInstance"):getProperty("m_bigBossInfo").m_BossState == 1) then
                        local rate = WorldBossController:call("getInstance"):getProperty("m_bigBossInfo").m_BossCitySpeed
                        local perRate = rate/3600
                        temp = getLang("102337",tostring(perRate),"1")
                    
                    elseif(WorldBossController:call("checkIsInbossScale")
                            and WorldBossController:call("getInstance"):getProperty("m_bossInfo").m_BossState == 1) then
                        local rate = WorldBossController:call("getInstance"):getProperty("m_bossInfo").m_BossCitySpeed
                        local perRate = rate/3600
                        temp = getLang("102337",tostring(perRate),"1")
                    
                    elseif (99) then -- cjytest GlobalData::shared()->worldConfig.fire[0] != 0 and effect != 0) {
                        per = 99 -- cjytest GlobalData::shared()->worldConfig.fire1[0]*60*2/(99 -- cjytest GlobalData::shared()->worldConfig.fire[0]*(1+effect))
                        temp = getLang("102337","1",tostring_1(per))
                    end
                end
            else 
                if (GlobalData:call("shared"):getProperty("serverType")==SERVER_DRAGON_BATTLE) then
                    local rate = 99 --cjytest ActivityController::getInstance()->wa_fire_k1
                    local perRate = rate/3600
                    temp = getLang("102337",tostring(perRate),"1")
                elseif (GlobalData:call("shared"):getProperty("serverType")==SERVER_BATTLE_FIELD) then
                    local rate = GlobalData:call("shared"):getProperty("wb_fire_k1")
                    local perRate = rate/3600
                    temp = getLang("102337",tostring(perRate),"1")
                elseif (GlobalData:call("shared"):getProperty("cityTileCountry") == NEUTRALLY) then
                    per = 99 -- cjytest GlobalData::shared()->worldConfig.fire[2]/(99 -- cjytest GlobalData::shared()->worldConfig.fire1[0]*60*2)
                    temp = getLang("102337",tostring(per),"1")
                else
                    per = 99 -- cjytest GlobalData::shared()->worldConfig.fire1[0]*60*2/99 -- cjytest GlobalData::shared()->worldConfig.fire[0]
                    temp = getLang("102337","1",tostring_1(per))
                    if(WorldBossController:call("checkIsInBigBossScale")
                       and WorldBossController:call("getInstance"):getProperty("m_bigBossInfo").m_BossState == 1) then
                        local rate = WorldBossController:call("getInstance"):getProperty("m_bigBossInfo").m_BossCitySpeed
                        local perRate = rate/3600
                        temp = getLang("102337",tostring(perRate),"1")
                    elseif(WorldBossController:call("checkIsInbossScale")
                       and WorldBossController:call("getInstance"):getProperty("m_bossInfo").m_BossState == 1) then
                        local rate = WorldBossController:call("getInstance"):getProperty("m_bossInfo").m_BossCitySpeed
                        local perRate = rate/3600
                        temp = getLang("102337",tostring(perRate),"1")
                    end
                end
            end
            m_statusDesc:setString(temp)
            m_timeTxt:setString(getLang("102336"))
            m_timeDesc:setString(getLang_1("102338",timestr.c_str()))   --多少分钟后火焰将熄灭
        else    --城堡不再燃烧
            m_defMsgLabel:setString(getLang("102341")) --你的城堡不着火了，但需要修理
            m_timeTxt:setString(getLang("102336"))
            m_timeDesc:setString(getLang("102344"))
            m_statusTxt:setString(getLang("102342"))
            m_statusDesc:setString(getLang("102343"))
           self:changeST(0)
        end
    end
    local pro = cityDefFix*1.0/cityDefMax
    pro = math.min(pro,1)
    pro = math.max(0, pro)
    self.m_defbar:setScaleX(pro)
    self.m_defbarLabel:setString(getLang("102170", tostring(cityDefFix), tostring(cityDefMax)))
    --cjytest m_defbarLabel:setString(getLang("102170", CC_CMDITOA(cityDefFix).c_str(), CC_CMDITOA(cityDefMax).c_str()))

end


function LuaCityDefenseView:showParticle()
    
	for i = 1, 4 do
		local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/UiFire_"..i)
		local particle2 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/UiFire_"..i)
        if nil ~= particle1 then
            self.m_fireNode1:addChild(particle1)
            particle1:setPosition(CCPoint(0, 0))
        end
        if nil ~= particle2 then
            self.m_fireNode2:addChild(particle2)
            particle2:setPosition(CCPoint(0, 0))
        end
	end

end

function LuaCityDefenseView:changeST(type )

	if type == 1 and m_st ~= type then
		m_st = type

		if GlobalData:call("shared"):getProperty("cityTileCountry") == 0 then
			--cjytest
		else
			-- local tmp_ptArray = CCPointArray:create(20)
	  --       tmp_ptArray:addControlPoint(ccp(0, -10))
	  --       tmp_ptArray:addControlPoint(ccp(90, 100))
	  --       tmp_ptArray:addControlPoint(ccp(-150, 50))
	  --       tmp_ptArray:addControlPoint(ccp(-50, 160))
	        -- local fireName = "WarFire_"
	        -- for i = 0, 3 do --(local i=0 i<tmp_ptArray->count() i++) {
	        --     for j = 1, 5 do 
	        --     	local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/WarFire_"..j)
	        --     	-- particle1:setPosition(tmp_ptArray:getControlPointAtIndex(i))
	        --     	self.m_smokeNode:addChild(particle)
	        --     end
	        -- end
	        for j = 1, 5 do 
	        	local particle = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/WarFire_"..j)
	        	particle:setPosition(ccp(0, -10))
	        	self.m_smokeNode:addChild(particle)
	        end
	        for j = 1, 5 do 
	        	local particle = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/WarFire_"..j)
	        	particle:setPosition(ccp(90, 100))
	        	self.m_smokeNode:addChild(particle)
	        end
	        for j = 1, 5 do 
	        	local particle = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/WarFire_"..j)
	        	particle:setPosition(ccp(-150, 50))
	        	self.m_smokeNode:addChild(particle)
	        end
	        for j = 1, 5 do 
	        	local particle = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/WarFire_"..j)
	        	particle:setPosition(ccp(-50, 160))
	        	self.m_smokeNode:addChild(particle)
	        end
		end

	elseif type == 0 and m_st ~= type then
		self.m_smokeNode:removeAllChildren()
	end


end

local acc = 20
local stop_acc = 40
local max_s = 500

function LuaCityDefenseView:onTouchBegan(x, y)
	
	return true
end
function LuaCityDefenseView:onTouchMoved(x, y)
	
end
function LuaCityDefenseView:onTouchEnded(x, y)
	
end


