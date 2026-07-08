local kingIsMine = false

local NationalWarHonorView = class("NationalWarHonorView",
	function()
		return PopupBaseView:create()
	end
)

function NationalWarHonorView:create()
	local view = NationalWarHonorView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
	Drequire("game.NationalWar.NationalWarHonorView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function NationalWarHonorView:ctor()
	self.databack = false
end

function NationalWarHonorView:initView()
	if self:init(true, 0) then
		self:setHDPanelFlag(true)
		self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()
		if self.ipadLike then
			self.ui.m_kingPic:setScale(0.6)
			self.ui.m_kingPic:setPositionY(self.ui.m_kingPic:getPositionY() - 50)
		else
			self.ui.m_kingPic:setScale(0.8)
			self.ui.m_functionNode:setPositionY(self.ui.m_functionNode:getPositionY() - 50)
		end

		self.nwCtl = require("game.NationalWar.NationalWarController")

		local localPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local jsonPath = localPath .. "crossThroneFlag.json"
		local atlasPath = localPath .. "crossThroneFlag.atlas"

		if (CCFileUtils:sharedFileUtils():isFileExist(jsonPath) and CCFileUtils:sharedFileUtils():isFileExist(atlasPath)) then
			local x, y = self.ui.m_statusNode:getPosition()
			local par = self.ui.m_statusNode:getParent()

			local aniObj1 = IFSkeletonAnimation:call("create", jsonPath, atlasPath)
			aniObj1:setToSetupPose()
			aniObj1:setAnimation(0, "animation", true)

			if self.ipadLike then
				aniObj1:setPosition(x - 240, y - 50) 
			else
				aniObj1:setPosition(x - 240, y - 160) 
			end
			
			par:addChild(aniObj1)

			local aniObj2 = IFSkeletonAnimation:call("create", jsonPath, atlasPath)
			aniObj2:setToSetupPose()
			aniObj2:setAnimation(0, "animation", true)

			if self.ipadLike then
				aniObj2:setPosition(x + 230, y - 50) 
			else
				aniObj2:setPosition(x + 230, y - 160) 
			end
			
			aniObj2:setScaleX(-1) 
			par:addChild(aniObj2)
		end

		self.m_data = {}
		self.ui.m_funLabel1:setString(getLang("9200780"))
		self.ui.m_funLabel2:setString(getLang("9200779"))
		self.ui.m_detailLabel:setString(getLang("9200841"))

		if self.nwCtl:isNewSeaWar() then
			self.ui.m_detailLabel:setVisible(false)
			self.ui.m_nodeWorship:setVisible(false)
			self.ui.m_funLabel2:setString(getLang("80000060"))
			self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
			self.swCtrl:reqKingdomHonorData()
		else
			self.nwCtl:requestHororData()
		end
		
		CCLoadSprite:call("loadDynamicResourceByName", "race_base")
		CCLoadSprite:call("loadDynamicResourceByName", "race_base2")

		self.ui.m_kingPic:setSpriteFrame(CCLoadSprite:call("loadResource", "mid_king_01.png"))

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

		self.hasKing = false

		return true
	end

	return false
end

function NationalWarHonorView:refreshView(param)
	if param == nil then return end
	local tbl = dictToLuaTable(param)
	dump(tbl, "refreshView param")
	self.ui.m_lblWorship:setString(getLang("9200840"))
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local myUid = playerInfo:getProperty("uid")

	if tbl.uid and tbl.uid ~= "" then

		kingIsMine = (myUid == tbl.uid)
		if kingIsMine then
			self.ui.m_lblWorship:setString(getLang("101305"))
		end

		self.kingUid = tbl.uid
		self.kingName = tbl.name
		self.kingPic = tbl.pic
		self.kingPicVer = tonumber(tbl.picver)
		self.kingdom = tbl.serverId
		self.kingAbbr = tbl.allianceAbbr

		self.kingdomStr = ""
		if self.kingdom ~= "" then
			self.kingdomStr = self.kingdomStr .. "#" .. self.kingdom
		end
		if self.kingAbbr ~= "" then
			self.kingdomStr = self.kingdomStr .. "(" .. self.kingAbbr .. ")"
		end

		self.ui.m_nameLabel:setString(self.kingdomStr .. " " .. self.kingName)
		self.ui.m_lblStatus:setString(self.kingdomStr .. " " .. self.kingName)
		--self.ui.m_headNode:removeAllChildren()
		self.hasKing = true
	else
		--没有霸主
		self.ui.m_nameLabel:setString(getLang("140257"))
		self.ui.m_lblStatus:setString(getLang("140257"))
	end

    self.databack = true

    self.visitCount = tbl.visitCount
    if self.visitCount and tonumber(self.visitCount) <=0 then
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprWorship, true)
    else
        if self.hasKing then 
            local par1 = ParticleController:call("createParticle", "Rose_3")
            par1:setScale(2.0)
            self.ui.m_nodeGlow:addChild(par1)
            local par2 = ParticleController:call("createParticle", "VIPGlow_3")
            par2:setScale(2.0)
            self.ui.m_nodeGlow:addChild(par2)
        end
    end
end

function NationalWarHonorView:setSeaWarView()
	local data = self.swCtrl.kingInfo
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local myUid = playerInfo:getProperty("uid")

	if data.uid and data.uid ~= "" then

		kingIsMine = (myUid == data.uid)
		if kingIsMine then
			self.ui.m_lblWorship:setString(getLang("101305"))
		end

		self.kingUid = data.uid
		self.kingName = data.name
		self.kingPic = data.pic
		self.kingPicVer = tonumber(data.picver)
		self.kingdom = data.serverId
		self.kingAbbr = data.allianceAbbr or ""

		self.kingdomStr = ""
		if self.kingdom ~= "" then
			self.kingdomStr = self.kingdomStr .. "#" .. self.kingdom
		end
		if self.kingAbbr ~= "" then
			self.kingdomStr = self.kingdomStr .. "(" .. self.kingAbbr .. ")"
		end

		self.ui.m_nameLabel:setString(self.kingdomStr .. " " .. self.kingName)
		self.ui.m_lblStatus:setString(self.kingdomStr .. " " .. self.kingName)
		--self.ui.m_headNode:removeAllChildren()
		self.hasKing = true
	else
		--没有霸主
		self.ui.m_nameLabel:setString(getLang("140257"))
		self.ui.m_lblStatus:setString(getLang("140257"))
	end

    self.databack = true
end

function NationalWarHonorView:onEnter()
	self:setTitleName(getLang("9200813"))
	if self.swCtrl:isInSeaWarServerMap() then
		self:setTitleName(getLang("80000061"))
	end
	local function callback1(param) self:refreshView(param) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "NationalWarPalaceMsg")
	registerScriptObserver(self, self.setSeaWarView, "MsgUpdateSWKingdomHonorData")
end

function NationalWarHonorView:onExit()
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "NationalWarPalaceMsg")
	unregisterScriptObserver(self, "MsgUpdateSWKingdomHonorData")
end

function NationalWarHonorView:onTouchBegan(x, y)
	for i = 1, 2 do
		if isTouchInside(self.ui["m_enum" .. i], x, y) then
			self.m_touchPoint = ccp(x, y)
			return true
		end
	end

	if isTouchInside(self.ui.m_sprWorship, x, y) 
	  and self.ui.m_nodeWorship:isVisible() then
		self.m_touchPoint = ccp(x, y)
		return true
	end

	return false
end

function NationalWarHonorView:onTouchEnded(x, y)
	if ccpDistance(self.m_touchPoint, ccp(x, y)) > 20 then return end

	local kingData = {
		uid = self.kingUid or "",
		name = (self.kingdomStr or "") .. (self.kingName or ""),
		pic = self.kingPic,
		picVer = self.kingPicVer,
	}
	
	for i = 1, 2 do
		if isTouchInside(self.ui["m_enum" .. i], x, y) then
			if i == 1 then
				local giftView = Drequire("game.NationalWar.NationalWarKingGiftView"):create("9200780", kingIsMine, kingData)
				PopupViewController:addPopupInView(giftView)
			elseif i == 2 and self.databack then
				if self.nwCtl:isNewSeaWar() then
					if self.swCtrl:isInSpecialState("kvk_award") then
						local view = Drequire("game.seaWar.elite.SeaWarIslandEliteView"):create()
						PopupViewController:addPopupInView(view)
					else
						CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000131"))
					end
				else
					local kingListView = Drequire("game.NationalWar.NationalWarKingListView"):create("9200779", kingData)
					PopupViewController:addPopupInView(kingListView)
				end
			end
			break
		end
	end 

	if isTouchInside(self.ui.m_sprWorship, x, y) 
		and self.ui.m_nodeWorship:isVisible()then
		if self.hasKing then
			self.nwCtl:reqKingVisitData()
			CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprWorship, true)
			self.ui.m_nodeGlow:removeAllChildren()
		else
			CCCommonUtilsForLua:call("flyHint", "", "", _lang("9200873"))
		end
	end
end

return NationalWarHonorView
