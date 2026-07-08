-- 新海域海域之王界面
local SeaWarKingInfoView = class("SeaWarKingInfoView",
	function()
		return PopupBaseView:create()
	end
)
SeaWarKingInfoView.__index = SeaWarKingInfoView

function SeaWarKingInfoView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar2_face")
    local view = SeaWarKingInfoView.new()
	Drequire("game.seaWar.king.SeaWarKingInfoView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function SeaWarKingInfoView:initView()
    CCLoadSprite:doResourceByCommonIndex(205, true)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    self.dataBack = false
	self.ui.m_lblStatus1:setString(string.format("%s:%s", _lang("52045343"), string.upper(self.swCtrl.curGroup)))
	self:createSpine()
    self.swCtrl:reqFightKingVisitInfo()
    
	return true
end

function SeaWarKingInfoView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function SeaWarKingInfoView:onTipBtnClick()
    -- FaqHelper:call("showSingleFAQ", "45265")
end

function SeaWarKingInfoView:onControlClickAward()
    if self.dataBack then
        local giftView = Drequire("game.NationalWar.NationalWarKingGiftView"):create("9200780", self.kingIsMine, self.kingData)
        PopupViewController:addPopupInView(giftView)
    end
end

function SeaWarKingInfoView:onControlClickWorship()
    self.swCtrl:reqFightKingVisit()
end

function SeaWarKingInfoView:onControlClickKingHistory()
    local view = Drequire("game.seaWar.king.SeaWarKingHistoryView"):create()
    PopupViewController:addPopupInView(view)
end

function SeaWarKingInfoView:onEnter()
	UIComponent:call("showPopupView", 1)
    gNotifierCenter:listen("MsgUpdateFightKingVisitInfo", self.refreshView, self)
	gNotifierCenter:listen("MsgUpdateFightKingWorshipTimes", self.refreshWorshipTime, self)
end

function SeaWarKingInfoView:onExit()
    gNotifierCenter:ignoreScope(self)
end

function SeaWarKingInfoView:refreshView(tbl)
    self.dataBack = true
    self.kingData = {
		uid = tbl.uid or "",
		name = tbl.name or "",
		pic = tbl.pic or "",
		picVer = tbl.picVer or "",
        serverId = tbl.serverId or "",
	}
    self.kingIsMine = tbl.uid == utils.getSelfUid()
	self:refreshWorshipTime(tbl)
    self:setKingInfo()
end

function SeaWarKingInfoView:refreshWorshipTime(tbl)
	if tbl.worshipTime then
		self.ui.m_lblStatus2:setString(getLang("80000269", tbl.worshipTime))
	end
end

function SeaWarKingInfoView:setKingInfo()
	self.ui.m_headNode:removeAllChildren()
	if not string.isNilOrEmpty(self.kingData.uid) then
		self.ui.m_lblName:setString(string.format("#%s%s", self.kingData.serverId, self.kingData.name))
		if (self.kingData.pic == "") then
			self.kingData.pic = "g044.png"
		else
			self.kingData.pic = self.kingData.pic .. ".png"
		end

		local icon = CCLoadSprite:call("createSprite", self.kingData.pic, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 100, true)
		self.ui.m_headNode:addChild(icon)

		if (CCCommonUtilsForLua:call("isUseCustomPic", self.kingData.picVer)) then
			local headImgNode = HFHeadImgNode:call("create")

			local picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", self.kingData.uid, self.kingData.picVer)
			headImgNode:call("initHeadImgUrl2", self.ui.m_headNode, picUrl, 1.0, 100, true)
		end
	else
		local icon = CCLoadSprite:call("createSprite", "despot_empty.png", CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 95, true)
		self.ui.m_headNode:addChild(icon)
		self.ui.m_lblName:setString(getLang("140257"))
	end
	self:addHeadParticle()
end

function SeaWarKingInfoView:addHeadParticle()
    if self.refreshParticle then
        return
    end
    self.ui.m_headParNode:removeAllChildren()
    self.ui.m_headParNode:setScale(0.88)
    local parTbl = {
        {"dawangguan_1.plist",0,40},
        {"dawangguan_2.plist",0,25},
        {"dawangguan_3.plist",0,10},
        {"dawangguan_4.plist",-45,15},
        {"dawangguan_5.plist",-43,15},
        {"dawangguan_6.plist",0,-10},
        {"dawangguan_7.plist",45,15},
        {"dawangguan_8.plist",43,15},
    }
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    for k, v in pairs(parTbl) do       
		local plistPath = rootPath .. "skinparticle/" .. v[1]
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(v[2], v[3])
			self.ui.m_headParNode:addChild(particle)
		end
    end 
    self.refreshParticle = true
end

function SeaWarKingInfoView:createSpine()
	local aniStr = "animation"
    local isLoop = true
    local wpath = cc.FileUtils:getInstance():getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath .. "SeaWarKingInfo.json"
    local atlas = dpath .. "sk_SeaWarKingInfo.atlas"
   
    if cc.FileUtils:getInstance():isFileExist(json) == true
        and cc.FileUtils:getInstance():isFileExist(atlas) == true then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then 
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, aniStr, isLoop)
	
			local function CallBack(event)
		
			end
			animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
			animationObj:setScale(1)
			self.ui.m_nodeSpine:addChild(animationObj)
		end
    end
end

return SeaWarKingInfoView
