--分享战绩

local AncestralTrialResultShareView = class("AncestralTrialResultShareView", function()
    return PopupBaseView:create()
end)
AncestralTrialResultShareView.__index = AncestralTrialResultShareView

local CustomUtility = Drequire("Editor.CustomUtility")

--------------------------------------------------------------------------
local SPINE_ARLAS = "sk_BattlefieldSpine_face.atlas"
-- rank：奖励排名
-- kill：击杀排名
function AncestralTrialResultShareView.create( rank,kill,endTime )
	local view = AncestralTrialResultShareView.new()
	Drequire("game.Battlefield.AncestralTrialResultShareView_ui"):create(view, 0)

	view:initView( rank,kill,endTime )
  	return view
end

function AncestralTrialResultShareView:initView( rank,kill,endTime )
	Dprint("AncestralTrialResultShareView:initView")

	self.v_rank = tonumber(rank) or 20
	self.v_kill = tonumber(kill) or 0
	self.v_endTime = tostring(endTime) or ""

	self.ui.m_btn:setOpacity(0)
	self.ui.m_nodeReward1:setVisible(false)
	self.ui.m_nodeReward2:setVisible(false)
	self.ui.m_nodeReward3:setVisible(false)
	self.ui.m_labelRank:setVisible(false)
	self.ui.m_labelTime:setVisible(false)
	self.ui.m_labelTip:setVisible(false)
	self.ui.m_rewardMaskNode:setVisible(false)
	self.ui.m_labelRank:setString(getLang('165225', self.v_rank))		--165225=第{0}名
	local battleTime = CCCommonUtilsForLua:call("timeStampToDHM", tonumber(endTime)/1000)	
	self.ui.m_labelTime:setString(getLang("105259")..battleTime) --战绩时间
	self.ui.m_labelTip:setString(getLang("3200118"))
	self.ui.m_labelReward1:setString(getLang('3200028'))				--3200028=排名奖励
	self.ui.m_labelReward3:setString(getLang('301120'))					--301120=分享奖励
	if self.v_kill > 0 then
		self.ui.m_labelReward2:setString(getLang('3200029'))				--3200029=消灭奖励
	else
		self.ui.m_labelReward2:setString(getLang('3200084'))				--3200084=您未击败其他玩家，未获得击杀奖励
	end

	self.getShareReward = 1
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn,getLang("4100023"))--分享
	self.ui.m_rewardMaskLabel:setString(getLang("4249602")) --今日已领取
	--战绩分享id
	self.m_shareId = "30005110"
	self.m_shareRewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "reward")
	GlobalData:call("requestRewardData", self.m_shareRewardId)
	self.v_utils = cc.FileUtils:getInstance()
	local _dpath = self.v_utils:getWritablePath() .. "dresource/"
	local _json = _dpath .. "BattlefieldAnim/chneg_bai.json"
	local _atlas = _dpath .. SPINE_ARLAS
	if self.v_utils:isFileExist(_json) and self.v_utils:isFileExist(_atlas) then
		local _spineBg = IFSkeletonAnimation:call("create", _json, _atlas)
		if _spineBg then
			self.ui.m_nodeSpine:addChild(_spineBg)
			local _animName1 = (self.v_rank == 1 and "cg_chuxian" or "sb_chuxian")
			local _animName2 = (self.v_rank == 1 and "cg_xunhuan" or "sb_xuanhuan")
			_spineBg:setAnimation(0, _animName1, false)
			local function CallBack(event)
				Dprint("AncestralTrialResultShareView:initView anim complete ",event.animation)
				if event.animation == _animName1 then
					Dprint("AncestralTrialResultShareView:initView anim complete11 ")
					_spineBg:setAnimation(1, _animName2, true)
					self:spineFinish()
				end
			end
			_spineBg:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
		end

		-- 读取数据
		local _xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_reward")
		if _xmlData then
			for k,v in pairs(_xmlData) do
				local _battleType = tonumber(v.battlefield) or 0
				if _battleType == Battlefield.Ancestral then
					local _rank = tonumber(v.rank) or 0
					if _rank == self.v_rank and v.type == '0' then
						self:setRewardData( v.type, v.reward )
					elseif _rank == self.v_kill and v.type == '1' then
						self:setRewardData( v.type, v.reward )
					end
				end
			end
		end
	else
		Dprint("AncestralTrialResultShareView:initView【error】not download",tostring(self.v_utils:isFileExist(_json)),tostring(self.v_utils:isFileExist(_atlas)))
	end
end

-- 设置奖励列表
function AncestralTrialResultShareView:setRewardData( type, rewardId )
	local _data = arrayToLuaTable(GlobalData:call("getCachedRewardData", rewardId))

	-- if #_data > 0 then
	-- 	self.ui:setTableViewDataSource('m_tableViewReward'..type, _data)
	-- end
	if #_data > 0 then
		local dis = 80
		local startPosX = 0
		local maxRowsNum = 6 --每行最多加载出来6个图标
		local count = 1
		for k,v in pairs(_data or {}) do
			local rewardNode = cc.Node:create()
			local itemData = {
			    type = 0,
			    itemId = tostring(v.value.id),
			    num = v.value.num
		    }
			local icon_node = cc.Node:create()
		    local iconSize = 60
		    local sprBG = CCLoadSprite:call("createSprite","BG_zhuangbeiwaikuang.png")
		    sprBG:setScale(0.7)
		    sprBG:setAnchorPoint(cc.p(0.5,0.5))
		    icon_node:setAnchorPoint(cc.p(0.5,0.5))		    
		    LibaoCommonFunc.createItemInfoShow(itemData, icon_node, iconSize, nil, nil, nil, true)
		    icon_node:addChild(sprBG)
		    if nil ~= v.value.num then
		    	local tipStr = 'x'..v.value.num
		    	local labelNum = CCLabelIF:call("create1", tipStr)
				labelNum:call("setFontSize", 16)
				labelNum:call("setColor",cc.c3b(236,220,170))
				labelNum:setPosition(cc.p(-30,-25))
				labelNum:setAnchorPoint(cc.p(0,0.5))
				icon_node:addChild(labelNum)
		    end

		    rewardNode:addChild(icon_node)
		    rewardNode:setPositionX(startPosX)
		    startPosX = startPosX + dis
		    if count <= maxRowsNum then
				self.ui["m_tableViewNode"..type]:addChild(rewardNode)
			end
			count = count + 1
		end
		self.ui["m_tableViewNode"..type]:setPosition(cc.p(-200,60))
	end
end

-- 第一波spine结束
function AncestralTrialResultShareView:spineFinish()
	local _dpath = self.v_utils:getWritablePath() .. "dresource/"
	-- 失败时播放粒子
	if self.v_rank ~= 1 then
		local _path = _dpath .. "BattlefieldAnim/"
		for i=1,6 do
			local _particle = ParticleController:call("createParticleForLua",_dpath .. "BattlefieldAnim/battlelose_0"..i..'.plist')
			if _particle then
				self.ui['m_nodeParticle'..i]:removeAllChildren()
				self.ui['m_nodeParticle'..i]:addChild(_particle)
			end
		end
	end

	local function callback()
		local _json = _dpath .. "BattlefieldAnim/baoxiang.json"
		local _atlas = _dpath .. SPINE_ARLAS
		if self.v_utils:isFileExist(_json) and self.v_utils:isFileExist(_atlas) then
			-- 第一个箱子
			local _spineBox1 = IFSkeletonAnimation:call("create", _json, _atlas)
			if _spineBox1 then
				self.ui.m_nodeSpineBox1:addChild(_spineBox1)
				_spineBox1:setAnimation(0, "animation", false)
				local function CallBack(event)
					self.ui.m_nodeSpineBox1:removeAllChildren()
					self.ui.m_nodeReward1:setVisible(true)
					if self.v_kill > 0 then
						-- 第二个箱子
						self.ui.m_labelRewardKill:setString(getLang('3200076', self.v_kill))	--3200076=击败{0}个玩家城堡
						local _spineBox2 = IFSkeletonAnimation:call("create", _json, _atlas)
						if _spineBox2 then
		
							self.ui.m_nodeSpineBox2:addChild(_spineBox2)
							_spineBox2:setAnimation(0, "animation", false)
							local function CallBack(event)
								self.ui.m_nodeSpineBox2:removeAllChildren()
								self.ui.m_nodeReward2:setVisible(true)
		
								self:spineFinish2()
							end
							_spineBox2:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
						end
					else
						self.ui.m_labelReward2:setPositionY(60)
						local _delay = cc.DelayTime:create(0.5)
						local _show = cc.Show:create()
						local function callback()  self:spineFinish2() end
						local _callback = cc.CallFunc:create(callback)
						self.ui.m_nodeReward2:runAction(cc.Sequence:create(_delay, _show, _callback))
					end
				end
				_spineBox1:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
			end
		else
			self:spineFinish2()
		end
	end

	-- 标题动画
	--[[local _scale0 = cc.ScaleTo:create(0, 5)
	local _show = cc.Show:create()
	local _scale1 = cc.ScaleTo:create(0.3, 1)
	local _callback = cc.CallFunc:create(callback)
	local _seq = cc.Sequence:create(_scale0, _show, _scale1, _callback)
	self.ui.m_labelRank:runAction(_seq)--]]

	--简化动画
	self.ui.m_labelRank:setVisible(true)
	self.ui.m_nodeReward1:setVisible(true)
	self.ui.m_labelTime:setVisible(true)
	self.ui.m_labelTip:setVisible(true)
	self.ui.m_nodeReward3:setVisible(true)
	if self.v_kill > 0 then
		-- 第二个箱子
		self.ui.m_labelRewardKill:setString(getLang('3200076', self.v_kill))	--3200076=击败{0}个玩家城堡		
		self.ui.m_nodeReward2:setVisible(true)
		self:spineFinish2()
	else
		self.ui.m_labelReward2:setPositionY(60)
		local _delay = cc.DelayTime:create(0.5)
		local _show = cc.Show:create()
		local function callback2()  self:spineFinish2() end
		local _callback = cc.CallFunc:create(callback2)
		self.ui.m_nodeReward2:runAction(cc.Sequence:create(_delay, _show, _callback))
	end

end

-- 第二波spine结束
function AncestralTrialResultShareView:spineFinish2()
	BattlefieldController.getInstance():reqAncestralShareData(self.v_endTime)
	local _fadeIn = cc.FadeIn:create(0.5)
	self.ui.m_btn:runAction(cc.Sequence:create(_fadeIn, nil))
	self.v_time = 60	
end

function AncestralTrialResultShareView:setShareData(dict)
	local _data = dictToLuaTable(dict)
	-- dump(_data,"hxq AncestralTrialResultShareView:setShareData")

	if _data and _data.params then
	
		local tempData = _data.params
		local isShared = tonumber(tempData.shared) --该战绩是否已经分享
		local lastShareTime = tempData.lastShareRewardTime --上次获得分享奖励的时间戳
		self:setRewardData("2", self.m_shareRewardId)
		--该战绩已经分享过
		if isShared == 1 then
			self.ui.m_btn:setEnabled(false)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn,getLang("180191"))--已分享
		end

		self.tomorrowTime = GlobalDataCtr.getTomorrowTime()
		local today = self.tomorrowTime - 24*60*60
		--今日已经分享过战绩
		if tonumber(lastShareTime)/1000 >= today then
			self.getShareReward = 0
			self.ui.m_rewardMaskNode:setVisible(true)
			self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:update() end, 1, false)
		else				
			self.ui.m_rewardMaskNode:setVisible(false)
			self.getShareReward = 1	
		end
		
	end
end

function AncestralTrialResultShareView:update( dt )
	-- 按照隔天刷新
	if self.getShareReward <= 0 then -- 显示倒计时
	    local curTime = GlobalData:call("getTimeStamp")
		if self.tomorrowTime <= 0 then
		    self.tomorrowTime = GlobalDataCtr.getTomorrowTime()
		end
	    self.m_deltTime = (self.tomorrowTime - curTime)
		if self.m_deltTime and self.m_deltTime > 0 then
	    	self.ui.m_timeLabel:setString(format_time(self.m_deltTime))
	    else
	    	self.getShareReward = 1
		end
	else
		self.ui.m_timeLabel:setString("")
	end	
end

function AncestralTrialResultShareView:onEnter( )
	registerScriptObserver(self, self.setShareData, 'AncestralTrialResultShareView:setShareData')
	local function onClaimed (ref)
		local tbl = dictToLuaTable(ref)
		local params = tbl.params or {}
        if nil ~= params.rewardArray then
            GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(params.rewardArray), true)
        end
    end
    local handler1 = self:registerHandler(onClaimed)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'AncestralTrialResultShareView:shareBack')
end

function AncestralTrialResultShareView:onExit( )
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
	unregisterScriptObserver(self, 'AncestralTrialResultShareView:setShareData')
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'AncestralTrialResultShareView:shareBack')
end

-- 点击
function AncestralTrialResultShareView:onClickBtn( )
	if false then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("180225"))
        return 
    end
    local function callback(tblData)
		if tblData.shareResult == 1 then
			--分享成功
			--发送分享成功协议
			BattlefieldController.getInstance():reqAncestralShare(self.m_shareId,self.v_endTime)
			self.ui.m_rewardMaskNode:setVisible(true)
			self.ui.m_btn:setEnabled(false)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn,getLang("180191"))
		end
	end
	local recordNode = self.ui.m_shareRootNode
	self.ui.m_btn:setVisible(false)
	local nodeSize = self.ui.m_shareRootNode:getContentSize()
	local texture = cc.RenderTexture:create(nodeSize.width,nodeSize.height)
	texture:beginWithClear(0, 0, 0, 1.0)
	recordNode:visit()
	texture:endToLua()
	self.ui.m_btn:setVisible(true)
	local fileName = "record_" ..self.v_endTime .. ".png"--getTimeStamp()
	self.m_picPath = CCFileUtils:sharedFileUtils():getWritablePath() .. fileName

	local function savePic( )
		texture:saveToFile(fileName,false)
	end
		-- 杀戮战场战绩分享奖励
	local function openShareView()
		--shareType, shareId, shareLink, callback, shareTag
		local view = Drequire("game.CommonPopup.CommonShareView"):create(3, self.m_shareId, self.m_picPath, callback, "AncestralTrialResultShare")
		if view and view:hasAnyShareChannel() then
			PopupViewController:addPopupView(view)	
		else
			callback({shareResult=1})
		end
	end
	local callFunc1 = cc.CallFunc:create(savePic)
	local callFunc2 = cc.CallFunc:create(openShareView)
	local delay = cc.DelayTime:create(0.05)
	local seq = cc.Sequence:create(callFunc1,delay,callFunc2)
	recordNode:runAction(seq)    
	
end

function AncestralTrialResultShareView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return AncestralTrialResultShareView