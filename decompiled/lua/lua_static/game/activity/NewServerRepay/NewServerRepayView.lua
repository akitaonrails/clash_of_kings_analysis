-- @Author:fenghaibin 
-- @Date: 2019-12-26
-- @Description: 新服累冲主页面

local superClass = require("game.LiBao.Repay.RepayViewEx")
local NewServerRepayView = class("NewServerRepayView",superClass)

function NewServerRepayView:create(viewSize)
	local view = NewServerRepayView.new()
	view.ctl = require("game.activity.NewServerRepay.NewServerRepayController").getInstance()
	if view:initView(viewSize) == false then
		return nil
	end
  	return view
end

function NewServerRepayView:initView(viewSize)
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
	if self:init(true, 0) == false then
		-- dump("NewServerRepayView init error")
    	return false	
	end
	self:setHDPanelFlag(true)
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local ccbiURL = ""
	ccbiURL = "ccbi/Lua_RepayViewEx1.ccbi"
	local CustomUtility = Drequire("Editor.CustomUtility")
	local ccbNode = CustomUtility:LoadUi(ccbiURL, self, self, true, 1, viewSize)
	if ccbNode == nil then
		-- dump("RepayViewEx loadccb error")
		return false
	end
	self.ccbNode = ccbNode
  	self:addChild(ccbNode)
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)
	self.m_closeNode:setVisible(false)

    return true
end

function NewServerRepayView:refreshView()
	self.repayRewards = self.ctl.repayRewards
 	self.m_startTime = self.ctl.m_startTime
 	self.m_endTime = self.ctl.m_endTime
 	self.m_newPayPoint = self.ctl.m_newPayPoint
 	self.m_oldPayPoint = self.ctl.m_oldPayPoint
 	self.curPayPoint = self.ctl.m_newPayPoint
 	self.m_faceInfo = self.ctl.m_faceInfo
    
    -- 标题
	self.m_titleLabel:setString(getLang("350523")) -- 350523=新服累计充值大回馈

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    self.descNode:setPositionX(320)

    -- 下方列表
 	self:initRewardList()

    -- 上方点数列表
    self:initPointList()
    -- 中间描述
    local needPoint = 0
    for index, reward in ipairs(self.repayRewards) do
        if self.curPayPoint < reward.point then
            needPoint = reward.point - self.curPayPoint
            -- dump(" index is: "..tostring(index).." needPoint is: "..tostring(needPoint))
            self:initListOffset(index, 2)
            if index > 3 then
                index = index - 2
                self:initListOffset(index, 1)
            end
            break
        end
    end
    local text = ""
    if needPoint == 0 then
        text = getLang("133265")  -- 已全部领奖
        self:initListOffset(#self.repayRewards)
    else
        text = getLang("133248", CC_CMDITOA(needPoint)) --133248=再购买{0}金币，就可免费领取更多奖励！
    end
    text = text.."\n"..getLang("101017") --101017=注意：活动期间充值不支持退款。
    self.m_shouldBuyLabel:setString(text)

    self.m_hasBuyLabel:setString(getLang("133247"))  --133247=已购买:
    self.m_listTitleLabel:setString(getLang("105848"))  --105848=活动奖励
    self.m_hasBuyNum:setString(tostring(self.curPayPoint))
    local numSize = self.m_hasBuyNum:getContentSize()
    self.m_hasBuyGold:setPositionX(self.m_hasBuyNum:getPositionX() + numSize.width+5)

    -- dump("self.m_faceInfo is: "..tostring(self.m_faceInfo))
  	if not string.isNilOrEmpty( self.m_faceInfo ) then
    	local tbl = string.split(self.m_faceInfo, ",")
    	if tbl[1] ~= "" then
		    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(tbl[1])
			
		    self.m_animShow:addChild(avatarShow)
			self.m_animShow:setScale(0.6)
		    if tbl[2] then
		    	avatarShow:setPositionX(tonumber(tbl[2]))
		    end
		    if tbl[3] then
		    	avatarShow:setPositionY(tonumber(tbl[3]))
		    end
		    if tbl[4] then
		    	avatarShow:setScale(tonumber(tbl[4]))
		    end
		end
	end

	local picName = "BG_leichong_head.png"
    local spr = CCLoadSprite:call("getSF", picName)
    if spr then 
        spr = CCLoadSprite:call("createSprite",picName)
        spr:setAnchorPoint(0.0,1)
    	self.m_nodeHeaderPic:addChild(spr)
    else
        -- dump(picName, "error+++:bg icon is not found")
        self.m_nodeHeaderPicOld:setVisible(true)
    end

	if CCCommonUtilsForLua:isFunOpenByKey("new_rank_recharge") then
		self.m_rankListNode:setVisible(false)
	    local par1 = ParticleController:call("createParticle", "Rose_3")
	    self.m_rankListPar:addChild(par1)
	    local par2 = ParticleController:call("createParticle", "VIPGlow_3")
	    self.m_rankListPar:addChild(par2)
	else
		self.m_rankListNode:setVisible(false)
	end
	CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, getLang("101101"))
	self:showRechargeLegendBtn()

	self:adaptForXS({{node=self.m_buyBtn,offy=Cocos_iPhoneXBottomSpace},
		{node=self.m_bottomLine1,offy=Cocos_iPhoneXBottomSpace}},
        {{node=self.m_bottomBg1,addH=Cocos_iPhoneXBottomSpace}})
end

function NewServerRepayView:onEnter()
	registerScriptObserver(self, self.refreshView, 'NewServerRepayView_show')
	self.ctl:requestInfo()

	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0)
end

function NewServerRepayView:onExit()
    unregisterScriptObserver(self, "NewServerRepayView_show")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function NewServerRepayView:update(dt)
	if self.m_endTime then
		local lastTime = self.m_endTime - getWorldTime()
		if lastTime > 0 then
			self.m_timeLeftLbl:setString(format_time(lastTime))
		else
			self.m_timeLeftLbl:setString("")
		end
	else
		self.m_timeLeftLbl:setString("")
	end
end

return NewServerRepayView