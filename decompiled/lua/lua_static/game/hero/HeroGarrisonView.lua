-- setup by lixiaoming
package.loaded["game.hero.HeroListNode"] = nil
-- package.loaded["game.hero.HeroManager"] = nil

local HeroList = require("game.hero.HeroListNode")
local HeroManager = require("game.hero.HeroManager")

local buildUuid=""
local currentHeroId=0
local garrisonState=true

local HeroGarrisonView = class("HeroGarrisonView",
    function()
        return PopupBaseView:create()
    end
)
HeroGarrisonView.__index = HeroGarrisonView

function HeroGarrisonView:create(param)
	local view = HeroGarrisonView.new()
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function HeroGarrisonView:initView(param)
	if self:init(true, 1) == false then
		print("SacrificeView init error")
    	return false
	end
	self:setHDPanelFlag(true)
	local winSize = cc.Director:getInstance():getIFWinSize()
	buildUuid=param.uuid
	garrisonState=param.garrisonState
	self.winSize = winSize
	local scale = winSize.height/960
    local spr = CCLoadSprite:createSprite("arcdlg.png")
    spr:setAnchorPoint(0.5,0.5)
    spr:setRotation(90)
    spr:setScale(6*scale)
    spr:setPosition(winSize.width*0.21,winSize.height*0.64)
    self:addChild(spr)
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/GarrisonView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	if m_bIsPad then
  		ccbiURL = "hdccbi/GarrisonView.ccbi"
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		print("HeroGarrisonView loadccb error")
		return false
	end
	self:call("setModelLayerOpacity",0)
	local bgScaleX = 1
	if m_bIsPad then
		bgScaleX = 2.51
		self:setContentSize(self.winSize)
	else
		self:setContentSize(nodeccb:getContentSize())
		local addHeight = winSize.height-self:getContentSize().height
		self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY()-addHeight)
		spr:setPositionY(spr:getPositionY()-addHeight)
		self.m_flagNode:setPositionY(self.m_flagNode:getPositionY()-addHeight/2)
		if addHeight>1 then
			self.m_flagNode:setScale(1.3)
		end
	end
  	
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end

	self:addChild(nodeccb)
	self.ccbNode = nodeccb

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

	local function heroPressCall(heroId)
		currentHeroId=heroId
		self:updateHeroEffectList()
	end

	CCCommonUtilsForLua:setButtonTitle(self.m_btnGarrison, getLang("169616"))
	self.m_titleTxt:setString(getLang("169616"))
	self.m_buffTitle1:setString(getLang("169618"))
	self.m_buffTitle2:setString(getLang("169634"))
	self.m_buffNode1:setContentSize(self.m_buffTitle2:getContentSize())
	self.m_buffTitle3:setString(getLang("169635"))
	self.m_buffNode2:setContentSize(self.m_buffTitle3:getContentSize())
	self.m_labelMessage:setString(getLang("169620"))
	local garrisonInfo,buildInfo = HeroManager:getBuildGarrisonInfo(param.buildId)
	MyPrint("param.buildId ", param.buildId)
	MyPrint(buildInfo)
	dump(buildInfo, "buildInfo")
	local title = ""
	if buildInfo then
		title = buildInfo.title
	end
	local strTitle = getLang(title)

	garrisonInfo = self:reverseTable(garrisonInfo)

	if strTitle ~= "" then
		self.m_buffTitle1:setString(strTitle)
	end
	self.buffList = {}
	local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.m_buffListNode:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        local mainNode = cc.Node:create();

        local totalHeight=5


        for i,v in ipairs(garrisonInfo) do
        	-- getLang(v.dialog)

      
        	local buffName = nil
        	-- 182 209 34
        	local myEffect, myEffectIds = self:getMyEffectValue(v.show)
        	local isSpecial = false
        	if buildInfo and buildInfo.spe_show and buildInfo.spe_show ~= "" then
        		for i,v in ipairs(myEffectIds) do
        			if string.find(buildInfo.spe_show, v) ~= nil then
        				isSpecial = true
        			end
        		end
        	end
        	if isSpecial then
        		buffName = self:getEffectDescLabel(getLang(v.dialog),mainNode,20,totalHeight,cc.c3b(182,209,234))
        	else
        		buffName = self:getEffectDescLabel(getLang(v.dialog),mainNode,20,totalHeight,cc.c3b(234,211,148))
        	end

        	if buffName == nil then
        		return
        	end

        	MyPrint("buffShow .... ", myEffect)
        	dump(v, "v")
        	local buffShow = self:getEffectDescLabel(self:getEffectValueDesc(tostring(myEffect),v),mainNode,398,totalHeight,cc.c3b(226,178,133))
        	local heroBuffShow = self:getEffectDescLabel("",mainNode,525,totalHeight,cc.c3b(53,195,46))

        	local buffShowInfo ={}
			buffShowInfo.label=heroBuffShow
			buffShowInfo.info=v
        	table.insert(self.buffList,buffShowInfo)
        	local labelHeight = buffName:getContentSize().height
        	if labelHeight<5 then
        		labelHeight = 21
        	end
        	totalHeight=totalHeight+labelHeight+8

        end
        mainNode:setContentSize(cc.size(self.m_buffListNode:getContentSize().width,totalHeight))
        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, 0))
        scrollView:setContentSize(mainNode:getContentSize())
        if totalHeight<self.m_buffListNode:getContentSize().height then
        	scrollView:setBounceable(false)
        	scrollView:setTouchEnabled(false)
        end
        scrollView:setContentOffset(CCPoint(0, scrollView:getViewSize().height - mainNode:getContentSize().height))

        self.m_buffListNode:addChild(scrollView)
    end

    --读取英雄数据创建左右滑动列表
    local dataListAll = HeroManager.getHeroInfo()
    local dataList = {}
    for k,v in pairs(dataListAll) do
    	if v.obtain == true then
    		if v.state == HeroState.Free or v.state == HeroState.Garrison then
				local dataInfo = {}
		        dataInfo.key = k
		        dataInfo.data = v
		        table.insert(dataList,dataInfo)
		    end
    	end
    end
    function sortById(a,b)
        return tonumber(a.key) < tonumber(b.key)
    end

    table.sort(dataList,sortById)

    local heroList = HeroList:create(self.m_heroListNode:getContentSize().height,heroPressCall,dataList)

	self.m_heroListNode:addChild(heroList)
	self.heroList=heroList

	self.heroList:setGarrisonHeroFirst(buildUuid)
	
	return true

end

function HeroGarrisonView:reverseTable(tab)
	MyPrint("HeroGarrisonView:reverseTable")
	dump(tab, "tab")
	local tmp = {}
	for i = 1, #tab do
		local key = #tab
		tmp[i] = table.remove(tab)
	end
	dump(tmp, "tmp")
	return tmp
end


function HeroGarrisonView:updateHeroEffectList()
	local heroEffectInfo = HeroManager.getHeroEffectInfo(currentHeroId)
	for i,v in ipairs(self.buffList) do
		local label = v.label
		local info = v.info
		local effectValue = 0
		if heroEffectInfo ~= nil then
			dump(heroEffectInfo, "heroEffectInfo")
			MyPrint("info.show ", info.show)
			effectValue = self:getHeroEffectValue(heroEffectInfo,info.show)
		end
		local effectDesc = self:getEffectValueDesc(effectValue,info)
		label:setString(effectDesc)
	end
	self:updateGarrisonButtonState()
end

function HeroGarrisonView:getHeroEffectValue(heroEffectInfo,effectType)
	local effectList = string.split(effectType, ";")
	local effectNum=0
	local curTime = LuaController:call("getTimeStamp")
	for i,v in ipairs(effectList) do
		for k,j in ipairs(heroEffectInfo) do
			local endT = tonumber(j.endTime)
			if endT > curTime then
			    if tonumber(v)==tonumber(j.effectId) then
			    	effectNum=effectNum+tonumber(j.effectNum)
			    end
			end
		end
	end
	return effectNum
end


function HeroGarrisonView:getEffectValueDesc(value,info)
	local valueDesc=string.format("%0.1f",value)
	if info~=nil then
		if info.sign=="1" then
			valueDesc = "+"..valueDesc
		elseif info.sign=="2" then
			valueDesc = "-"..valueDesc
		end

		if info.percent=="1" then
			valueDesc = valueDesc.."%"
		end
	end
	return valueDesc
end


function HeroGarrisonView:getMyEffectValue(effectData)
	if effectData == "" then
		return 0, {}
	end
	local effectList = string.split(effectData, ";")
	local effectNum=0
	for i,v in ipairs(effectList) do
		local num = CCCommonUtilsForLua:call("getEffectValueByNum", tonumber(v))
		local buildValue = FunBuildController:call("getBuildingEffectByType",tostring(v))
		effectNum=effectNum+num+buildValue
	end
	return effectNum, effectList
end

function HeroGarrisonView:getEffectDescLabel(labelMsg,parentNode,posX,posY,color)
	local label = cc.Label:createWithSystemFont(labelMsg,"Helvetica",18)
	label:setAnchorPoint(0,0)
	parentNode:addChild(label)
	label:setPosition(posX,posY)
	label:setColor(color)
	return label
end


function HeroGarrisonView:onEnter()
end

function HeroGarrisonView:onExit()
end

function HeroGarrisonView:onTouchBegan(x, y)
	return true
end

function HeroGarrisonView:onTouchMoved(x, y)
end

function HeroGarrisonView:onTouchEnded(x, y)
end

function HeroGarrisonView:onTipBtnClick()
	LuaController:call("showFAQ","45247")
end

function HeroGarrisonView:onGarrisonClick()
	if garrisonState==false then
		YesNoDialog:show(getLang("169698"), nil)
		return
	end
	local dataList = HeroManager.getHeroInfo()
	local heroInfo = dataList[currentHeroId]
	local function heroGarrisonCall()
		self.heroList:updateList()
		self:updateGarrisonButtonState()
		CCSafeNotificationCenter:call("postNotification", "UpdateGarrisonHeroState")
	end
	if heroInfo.state==1 then
		HeroManager.heroGarrison(currentHeroId,buildUuid,heroGarrisonCall)
	end
	if heroInfo.state==2 then
		HeroManager.cancleGarrison(currentHeroId,buildUuid,heroGarrisonCall)
	end
end


function HeroGarrisonView:updateGarrisonButtonState()
	local color = cc.c3b(115,115,115)
	CCCommonUtilsForLua:setButtonTitle(self.m_btnGarrison, getLang("169616"))
	self.m_btnGarrison:setEnabled(false)
	local garrison = tonumber(CCCommonUtilsForLua:getPropById(tostring(currentHeroId), "garrison"))
	local dataList = HeroManager.getHeroInfo()
	local heroInfo = nil
	if dataList ~= nil then
		heroInfo = dataList[currentHeroId]
	end
	if heroInfo ~= nil and garrison==1 then
		if heroInfo.state == 1 then
			self.m_btnGarrison:setEnabled(true)
			color = cc.c3b(53,195,46)
		elseif heroInfo.state == 2 then
			if heroInfo.buildUuid == tostring(buildUuid) then
				CCCommonUtilsForLua:setButtonTitle(self.m_btnGarrison, getLang("111906"))
	            self.m_btnGarrison:setEnabled(true)
	            color = cc.c3b(226,178,133)
            end
		end
	end

	if self.buffList ~= nil then
		for i,v in ipairs(self.buffList) do
			local label = v.label
			label:setColor(color)
	    end
	end
end

function HeroGarrisonView:getGuideNode(key)
    if key == "LUA_HG_eff1" and self.m_buffNode1 then
    	local function callBack()
            CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("LUA_HG_eff1"))
        end
		
        return self.m_buffNode1
    elseif key == "LUA_HG_eff2" and self.m_buffNode2 then
    	local function callBack()
            CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("LUA_HG_eff2"))
        end
		
        return self.m_buffNode2
    end
end


return HeroGarrisonView







