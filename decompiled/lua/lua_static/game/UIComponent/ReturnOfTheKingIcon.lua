local ReturnOfTheKingIcon = class("ReturnOfTheKingIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local DailyActivityManager = require("game.dailyActivity.DailyActivityManager")

function ReturnOfTheKingIcon.create(iconSize, contentSize)
	local view = ReturnOfTheKingIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function ReturnOfTheKingIcon:initView(iconSize, contentSize)
	self:setContentSize(iconSize)

	self:initAnimationNew()
	self.ctl = ToNewServerController.getInstance()
	if self:isUsingOld() then
		self.luckyReturnSpr = CCLoadSprite:createSprite("icon_king_return.png")


		if self.luckyReturnSpr then
			CCCommonUtilsForLua:setSpriteMaxSize(self.luckyReturnSpr, iconSize.width * 0.9, true)
			self.luckyReturnSpr:setPosition(cc.p(iconSize.width * 0.5, iconSize.height * 0.5))
			self:addChild(self.luckyReturnSpr)
		end

		local sprBg = CCLoadSprite:call("createSprite", "shengdianBoard_03.png")
		if sprBg then
			sprBg:setPosition(cc.p(iconSize.width * 0.5, 10))
			self:addChild(sprBg)
		end
		local text = getLang("176188")
		--王者归来
		self.label = cc.Label:createWithSystemFont(text, "Helvetica", 16, cc.size(0.0, 0))
		if self.label then
			self.label:setColor(cc.c3b(255, 250, 230))
			self.label:setPosition(sprBg:getPosition())
			self:addChild(self.label)
		end
	else
		local sprBg = CCLoadSprite:call("createSprite", "shengdianBoard_03.png")
		if sprBg then
			sprBg:setPosition(cc.p(iconSize.width * 0.5, 4))
			self:addChild(sprBg)
		end
		self.label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0, 0))
		if self.label then
			self.label:setColor(cc.c3b(255, 250, 230))
			self.label:setPosition(sprBg:getPosition())
			self:addChild(self.label)
		end
	end

	-- self.isFunOpen = CCCommonUtilsForLua:isFunOpenByKey("k_return")
	
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

	self.registerTime = playerInfo:getProperty("registerTime")
	self.m_sceneId = SceneController:call("getCurrentSceneId")
	self:updateUI()

	return true
end

function ReturnOfTheKingIcon:updateUI()
	--[[ 
	旧的逻辑是UI上的王者归来ICON提供的是激活码界面，而且是来新服2个小时内显示，激活后 本地的king_return_old_uid 和 king_return_token都清空
    现在我们依然清空，因为服务器上需要记录下状态
    显示：增加新的或条件-->活动中心里有该活动 && 取消俩小时限制
    此时点击icon会做出判断：俩小时内未激活，跳到激活界面/  否则还显示则说明活动中心有该活动，点击后跳转到王者归来界面
    local ctl = ToNewServerController.getInstance()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local now = getTimeStamp()
	local registerTime = playerInfo:getProperty("registerTime")
	if now - registerTime > 7200 or 0 ~= ctl.status then -- 注册两小时内激活
		self.m_kingReturnNode:setVisible(false)
		return
	end
    local oldUid = cc.UserDefault:getInstance():getStringForKey('king_return_old_uid', '')
    if self.sceneId == SCENE_ID_MAIN and CCCommonUtilsForLua:isFunOpenByKey("k_return") and '' ~= oldUid then
     self.m_kingReturnNode:setVisible(true)
    else
     self.m_kingReturnNode:setVisible(false)
    end
 --]]
	--测试
	-- if not self.isFunOpen then
	-- 	self:setVisible(false)
	-- 	return
	-- end

	if self.m_sceneId ~= SCENE_ID_MAIN then
		self:setVisible(false)
		return
	end

	local isActOpen = false
	if ActivityController.getInstance():isActivityOpen("57242") then
		local isSpeAct, endTime = DailyActivityManager.getSpecialActivityEndtime("57242")
		-- dump(endTime,"hxq endTime is")
		if endTime > 0 then
			isActOpen = true
		end
	end

	if 0 == self.ctl.status then -- 前往新服后未激活
		self.kingReturnState = 0 --未激活状态
		local now = getTimeStamp()
		if now - self.registerTime > 86400 * 14 and self.label then -- 未激活状态最多显示14天
			self:setVisible(false)
			return
		end
	else
		self.kingReturnState = self.ctl.status
		--判断有没有该活动
		--57241 幸运回归
		--57242 王者归来
		if not isActOpen then
			self:setVisible(false)
			return
		end
	end
	local oldUid = cc.UserDefault:getInstance():getStringForKey("king_return_old_uid", "")
	if "" == oldUid and not isActOpen then
		self:setVisible(false)
		return
	end

	
	local now = getTimeStamp()
	if self.ctl.endTime > now and self.label then
		local endtime = self.ctl.endTime - now
		self.label:setString(CC_SECTOA(endtime))
	end
	self:setVisible(true)
end
function ReturnOfTheKingIcon:touchEvent()
	--没有激活
	-- if self.kingReturnState == 0 then
	--     local view = Drequire('game.activity.toNewServer.KingReturnPasteKeyView')
	--     PopupViewController:call("addPopupView", view:create())
	--已激活，则打开王者归来
	-- else
    local view = Drequire("game.activity.toNewServer.KingReturnView"):create()
	PopupViewController:addPopupInView(view)
end

function ReturnOfTheKingIcon:onSceneChanged(sceneId)
	self.m_sceneId = sceneId
	self:updateUI()
end

function ReturnOfTheKingIcon:updateEvent()
	self:updateUI()
end

function ReturnOfTheKingIcon:initAnimationNew()
	self.usingOld = true
	CCLoadSprite:call("loadDynamicResourceByName", "kingreturn_icon_face")
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local skin_file = rootPath .. "sk_kingreturn_icon_face.atlas"
	local skin_json = rootPath .. "skinparticle/kingreturn_icon_face.json"

	if cc.FileUtils:getInstance():isFileExist(skin_json) and cc.FileUtils:getInstance():isFileExist(skin_file) then
		local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
		if animationObj then
			local aniName
			if CCCommonUtilsForLua:call("getLanguage") == "zh_CN" then
				aniName = "return_icon_chinese"
			else
				aniName = "return_icon_english"
			end

			animationObj:setPositionY(animationObj:getPositionY() + 6)
			animationObj:setScale(0.85)
			animationObj:setAnimation(0, aniName, true)
			animationObj:setContentSize(cc.size(99999, 99999))
			self.usingOld = false

			self:addChild(animationObj)
		end
	end
end

function ReturnOfTheKingIcon:isUsingOld()
	return self.usingOld
end

return ReturnOfTheKingIcon
