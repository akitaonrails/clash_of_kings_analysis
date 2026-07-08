local FestivalActivitiesDragonCaveNode = class("FestivalActivitiesDragonCaveNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesDragonCaveNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesDragonCaveNode_v2_ui"
end
function FestivalActivitiesDragonCaveNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActivitiesDragonCaveNode:create(actId, ccb_ui)
	local node = FestivalActivitiesDragonCaveNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesDragonCaveNode:initNode( )
	dump("FestivalActivitiesDragonCaveNode:initNode ", self.actId)
	return true
end

function FestivalActivitiesDragonCaveNode:initBase()
	self.m_dragonCaveCtl = require("game.FestivalActivities.FestivalActivitiesDragonCaveController").getInstance()

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)

	-- self.actIdExt = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	for i = 1, 3 do
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnDonate" .. i], getLang("114045")) -- 114045=获取
	end
	self.ui.txt_content:setString(getLang("4249948")) -- 4249948=巨龙巢穴还未被发现\n收集线索，寻找巢穴
	self.ui.txt_title1:setString(getLang("4249949")) -- 4249949=王国线索进度
	self.ui.txt_title2:setString(getLang("4249950")) -- 4249950=提交线索，增加进度
	self.m_cavePoint = cc.p(0, 0)
	self.m_caveIndex = 0
end

function FestivalActivitiesDragonCaveNode:onEnter()
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
	
	local tempActId = self.actId
	local function callback2(dict)
		if dict then
			local tbl = dictToLuaTable(dict)
			local tblData = {}
			tblData[1] = {itemId = tbl.itemId, itemNum = tonumber(tbl.num)}
			require("game.FestivalActivities.FestivalActivitiesDragonCaveController").getInstance():reqDonate(tempActId, tblData)
		end
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "Msg.NaiYouNumSelect.Finished")
	self.m_dragonCaveCtl:reqData(self.actId) -- 请求数据
end

function FestivalActivitiesDragonCaveNode:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "Msg.NaiYouNumSelect.Finished")
end

function FestivalActivitiesDragonCaveNode:onTouchBegan(x, y)

end

function FestivalActivitiesDragonCaveNode:onTouchEnded(x, y)

end

local function getItemCount(itemId)
	local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
	if tinfo then
		return tinfo:call("getCNT")
	end
	return 0
end

function FestivalActivitiesDragonCaveNode:updateUI()
	Dprint("FestivalActivitiesDragonCaveNode:updateUI ")
	local data = self.m_dragonCaveCtl:getData(self.actId)
	if not data then
		return
	end

	--巢穴资源田
	if data.monsterData and data.monsterData.pointId and tonumber(data.monsterData.pointId) > 0 then
		self.ui.node_jump:setVisible(true)
		local location = WorldController:call("getPointByIndex", atoi(data.monsterData.pointId))
		self.ui.txt_content:setString(getLang("4249953", "(" .. tostring(location.x) .. "," .. tostring(location.y) .. ")"))-- 4249953=巨龙巢穴已发现{0}\n快去偷取巨龙宝藏
		self.m_caveIndex = tonumber(data.monsterData.pointId)
		self.m_cavePoint = location
		
        --particle
        self.ui.node_btnParticle:removeAllChildren()
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local plistPath = rootPath .. "skinparticle/s8_FingerDown_3.plist"
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.node_btnParticle:addChild(particle)
        end
	else
		self.ui.node_jump:setVisible(false)
		self.ui.txt_content:setString(getLang("4249948")) -- 4249948=巨龙巢穴还未被发现\n收集线索，寻找巢穴
	end

	--捐献
	local donateItemTbl = {}
	if data.donateItemTbl then
		donateItemTbl = data.donateItemTbl
		local itemPicCreated = true
		for i = 1, 3 do
			local itemId = ""
			if i <= #donateItemTbl then
				itemId = donateItemTbl[i]
			end
			local count = getItemCount(itemId)
			local btnTxt = count > 0 and getLang("4249951") or getLang("114045") -- 4249951=提交 114045=获取
			CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnDonate" .. i], btnTxt)
			if self.m_itemPicCreated then
				self.ui["m_iconNumLabel" .. i]:setString(tostring(count))
			else
				self.ui["m_iconSpNode" .. i]:removeAllChildren()
				if itemId ~= "" then
					local tbl = {itemId = itemId, type = 0, num = count}
					LibaoCommonFunc.createItemInfoShow(tbl, self.ui["m_iconSpNode" .. i], 70, nil, self.ui["m_iconNumLabel" .. i], nil, true)
					local bg = self.ui["m_iconSpNode" .. i]:getChildByTag(100)
					if bg then
						bg:setVisible(false)
					end
				else
					itemPicCreated = false
				end
				self.ui["m_iconNumLabel" .. i]:setString(tostring(count))
			end
		end
		self.m_itemPicCreated = itemPicCreated
	end

	--进度条
	if data.progressData and #data.progressData > 0 then
		dump(data.progressData, "data.progressData")
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data.progressData)
		if view then
			self.ui.m_nodeProgress:removeAllChildren()
			self.ui.m_nodeProgress:addChild(view)
		end
	end
end

function FestivalActivitiesDragonCaveNode:onDonate(index)
	local function showItemGetView(itemId)
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
	end
	local data = self.m_dragonCaveCtl:getData(self.actId)
	local donateItemTbl = {}
	if data then
		donateItemTbl = data.donateItemTbl
	end
	local totalCount = 0
	local tblTotalData = {}
	for i = 1, 3 do
		if i <= #donateItemTbl then
			local itemId = donateItemTbl[i]
			local count = getItemCount(itemId)
			if index == i then
				if count < 1 then
					showItemGetView(itemId)
				elseif count == 1 then
					local tblData = {}
					tblData[1] = {itemId = itemId, itemNum = count}
					self.m_dragonCaveCtl:reqDonate(self.actId, tblData)
				else
					local dict = CCDictionary:create()
					dict:setObject(CCString:create("ToolNumSelectView"), "name")
					dict:setObject(CCString:create(tostring(itemId)), "itemId")
					dict:setObject(CCString:create("31"), "opFrom")
					dict:setObject(CCString:create(""), "targetId")
					LuaController:call("openPopViewInLua", dict)
					self.curDonateIndex = index
				end
				return
			elseif count >= 1 then
				totalCount = totalCount + count
				tblTotalData[#tblTotalData + 1] = {itemId = itemId, itemNum = count}
			end
		end
	end
	if index == 0 then
		if totalCount < 1 then
			if 1 <= #donateItemTbl then
				showItemGetView(donateItemTbl[1])
			end
		else
			self.m_dragonCaveCtl:reqDonate(self.actId, tblTotalData)
		end
	end
end

function FestivalActivitiesDragonCaveNode:onDonate1Click()
	self:onDonate(1)
end

function FestivalActivitiesDragonCaveNode:onDonate2Click()
	self:onDonate(2)
end

function FestivalActivitiesDragonCaveNode:onDonate3Click()
	self:onDonate(3)
end

function FestivalActivitiesDragonCaveNode:onClickBtnNormal(  )
	if SceneController:call("getCurrentSceneId") == 11 then
        WorldMapView:call("gotoTilePoint", self.m_cavePoint)
        WorldMapView:call("openTilePanel", self.m_caveIndex)
        PopupViewController:call("removeAllPopupView")
    else
        SceneController:call("gotoScene", 11, false, true, self.m_caveIndex)
    end
end

return FestivalActivitiesDragonCaveNode