--[[ 
	主城装扮
 ]]
local s_search_height = 68

local AvatarViewEx = class("AvatarViewEx", function (  )
	return ArcPopupBaseView:call("create", 7)
end)

local AvatarCell = Drequire("game.avatar.AvatarCell")
local AvatarTagCell = Drequire("game.avatar.AvatarTagCell")

local avatar_view_ins = nil
local likeButtonClick = false
-- 用于标识搜索按钮是否点击
local SearchStoreclick = false

ccb = ccb or {}
ccb["cloud"] = ccb["cloud"] or {}

require("game.avatar.AvatarController")

local PAGE_STORE = 0
local PAGE_WARDROBE = 1

local SCENE_IMPERIAL = 0
local SCENE_WORLD = 1

local SkinScaleMgrIns = require('game.skinScale.SkinScaleMgr').getInstance()
AvatarViewEx.__index =  AvatarViewEx
function AvatarViewEx.create(activeStoreTag)
	local view = AvatarViewEx.new()
	Drequire("game.avatar.AvatarViewEx_ui"):create(view, 1)
    if view:initSelf(activeStoreTag) then
        return view
    end
    return nil
end

function AvatarViewEx:ctor(  )
	Dprint('AvatarViewEx:ctor')
	avatar_view_ins = self
	self.page = PAGE_STORE
	self.scene = SCENE_IMPERIAL
	self.touchIndex = nil
	self.m_isChangingScene = false

	-- 搜索开关
	self.m_searchFunOn = false

	-- 数据
	self.m_storeData = {}			-- 所有的商城数据
	self.m_wardrobeData = {}		-- 所有的装扮数据

	-- 页签的数组
	self.m_storeTags = {}
	self.m_wardrobeTags = {}

	-- 记录激活的页签
	self.m_activeStoreTag = AvatarType_Diamond
	if GlobalDataCtr.checkIsGreenServer() then
		self.m_activeStoreTag = AvatarType_Coin
	end
	
	self.m_activeWardrobeTag = AvatarType_Castle
	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		self.m_activeWardrobeTag = AvatarType_None
	end

	-- 记录激活的index(每个tab里被点击的cellIndex)
	self.m_activeStoreIndexTable = {}
	self.m_activeWardrobeIndexTable = {}

	self.ctl = AvatarController:getInstance()
	self.ctl:refreshSellItemsInStore() -- refresh on msg
	
	self.itemidToId = self.ctl.itemidToId

end
function AvatarViewEx:SetLikeButtonClick()
	likeButtonClick = true
end

function AvatarViewEx:initSelf( activeStoreTag )
	Dprint('AvatarViewEx:initSelf', activeStoreTag)
	if FunOpenController:isUnlock("fun_avatar", true) == false then
		return false
	end

	self:call("setIsLua", true)
	self:call("setModelLayerDisplay", false)
	if activeStoreTag then
		self.m_activeStoreTag = activeStoreTag
	end
	local winsize = cc.Director:getInstance():getIFWinSize()
	-- if DynamicResourceController2:call("checkDynamicResource", "avatar_icon") == false then
	-- 	-- E100091=领主大人，资源下载中，请稍后尝试操作。
	-- 	CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
	-- 	return false
	-- end
	CCLoadSprite:call("loadDynamicResourceByName", "dress_intr_face")
	CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon")
	CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon2")
	CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon2_ext")
	CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon2_ext2")
	CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon2_ext3")
	CCLoadSprite:call("loadDynamicResourceByName", "avatar_zhanshi_icon_face")
	CCLoadSprite:call("loadDynamicResourceByName", "race_base")
	CCLoadSprite:call("loadDynamicResourceByName", "race_base2")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "SkinFetter_face")
	CCLoadSprite:call("loadDynamicResourceByName", "SkinScaleFree_face")
	CCLoadSprite:call("loadDynamicResourceByName", "skycity_map")
	CCLoadSprite:call("loadDynamicResourceByName", "avatar_world_bg")
	
    -- CCLoadSprite:call("doResourceByCommonIndex", 310, true)
	Dprint('AvatarViewEx:initSelf loadDynamicResourceByName')
	if getIsLowView() then
		local posY = self.ui.m_arcdlg:getPositionY()
		local arcdlySize = self.ui.m_arcdlg:getContentSize()
		self.ui.m_arcdlg:setScaleY(posY * 2 / arcdlySize.height)
	end

    self.m_civPreviewNode = cc.Node:create()
    self:addChild(self.m_civPreviewNode, -2000)
    self.m_civPreviewNode:setPosition(320, 610)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:call("setTouchEnabled", true)
	self:call("setSwallowsTouches", true)
	self:call("setNeedCheckUpperAllAtOneceListenner", true)

	--【Awen】皮肤羁绊
	self.ui.m_nodeFetters:setVisible(CCCommonUtilsForLua:isFunOpenByKey("skin_fetters"))
	--【Awen】装扮分页签
	self.ui.m_nodeUseAll:setVisible(false)
	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		self.ui.m_nodeTab:setVisible(true)
		self.ui.m_btnIndex:setVisible(true)

		self.ui.m_roomNode:setVisible(false)
		if CCCommonUtilsForLua:isFunOpenByKey("skin_fetters") then
			self.ui.m_nodeFetters:setPositionY(self.ui.m_nodeDressIntr:getPositionY())
			self.ui.m_nodeDressIntr:setPositionY(self.ui.m_roomNode:getPositionY())
		else
			self.ui.m_sceneNode:setPositionY(self.ui.m_sceneNode:getPositionY() - 40)
			self.ui.m_nodeDressIntr:setPositionY(self.ui.m_nodeDressIntr:getPositionY() + 40)
		end	
		if GlobalDataCtr.checkIsGreenServer() then
			self.ui.m_btnIndex:setVisible(false)
		else			
			local _x = self.ui.m_tagNode:getPositionX()
			local _size = self.ui.m_tagNode:getContentSize()
			self.ui.m_tagNode:setPositionX(_x + 100)
			self.ui.m_tagNode:setContentSize(cc.size(_size.width - 100, _size.height))
		end		
		
		local _frame = CCLoadSprite:call("getSF", "dresstype_index.png")
        if _frame then
			CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_btnIndex, "dresstype_index.png")
		end		
	else
		self.ui.m_nodeTab:setVisible(false)
		self.ui.m_btnIndex:setVisible(false)
		self.ui.m_label6:setString(getLang("111901"))	--111901=去装扮
	end

	local handler = ImperialTouchHandler:call("create")
	handler:setAnchorPoint(cc.p(0, 0))
	handler:setContentSize(cc.size(640, 800))
	self.ui.m_imperialTouchNode:addChild(handler)
	self.m_impTouchHandler = handler

	self.m_gridView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_gridView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_gridView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_gridView:setDelegate()
	self.m_gridView:setTouchEnabled(true)
	self.m_gridView:setSwallowsTouches(true)
	self.ui.m_listNode:addChild(self.m_gridView)

	self.m_searchFunOn = CCCommonUtilsForLua:isFunOpenByKey("SearchSkin") 
	if self.ui.m_searchNode then
		if not self.m_searchFunOn then
			self.ui.m_searchNode:setVisible(false)
		else
			self.ui.m_searchNode:setScale(0);
			s_search_height = self.ui.m_searchNode:getContentSize().height;
			self.s_show_search_will = false
			self.s_show_search_now = false
			self.m_searchName = ""
			self.m_gridView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
			self.ui.m_searchNode:setPositionY(self.ui.m_listNode:getContentSize().height - self.ui.m_searchNode:getContentSize().height/2)
			-- self:createEditBox()
		end
	end

	local function cellSizeForTableMain( view, idx )
		return self:cellSizeForTableMain(view, idx)
	end

	local function tableCellAtIndexMain( view, idx )
		return self:tableCellAtIndexMain(view, idx)
	end

	local function numberOfCellsInTableViewMain( view )
		return self:numberOfCellsInTableViewMain(view)
	end

	self.m_gridView:registerScriptHandler(cellSizeForTableMain,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_gridView:registerScriptHandler(tableCellAtIndexMain,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_gridView:registerScriptHandler(numberOfCellsInTableViewMain,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

	------------------------------------------------------------------------
	self.m_tableView1 = cc.TableView:create(self.ui.m_tagNode:getContentSize())
	self.m_tableView1:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView1:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView1:setDelegate()
	self.m_tableView1:setAnchorPoint(cc.p(0, 0))
	self.m_tableView1:setSwallowsTouches(true)
	self.ui.m_tagNode:addChild(self.m_tableView1)

	local function cellSizeForTable( view, idx )
		return self:cellSizeForTable(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tableView1:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView1:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView1:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

	self.ui.m_worldSpr:setVisible(true)
	self.ui.m_label5:setString(getLang("139503"))		-- 139503=世界
    self.ui.m_citySpr:setVisible(false)

	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		self.ctl:reqStoreData()
	else
		self:generateStoreData()
	end

	-- UI最上方显示钻石数量
    self.ui.m_crystalSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "diamond.png"))
    self.ui.m_crystalLabel:setString("0")
    if PlayerInfoController:getCrystalGold() then
	    self.ui.m_crystalLabel:setString(CC_CMDITOA(PlayerInfoController:getCrystalGold()))
	end
    CCCommonUtilsForLua:call("setSpriteMaxSize",  self.ui.m_crystalSprite, 64, true)
    if not CCCommonUtilsForLua:isFunOpenByKey("diamond_show") then
    	self.ui.m_crystalSprite:setVisible(false)
    	self.ui.m_crystalLabel:setVisible(false)
	end
	-- UI最上方显示金币数量
	self.ui.m_goldLabel:setString(CC_CMDITOA(GlobalData:call("getPlayerInfo"):getProperty("gold")))
	if self.ui.m_mysterypieceLabel then
		self.ui.m_mysterypieceLabel:setString(CC_CMDITOA(ToolController:call("getToolInfoForLua", 215206):call("getCNT")))
	end

	local default_currId = AvatarController:getInstance():getItemDefaultCurrId()
	if CCCommonUtilsForLua:isFunOpenByKey("mysterypiece_page") and ToolController:call("getToolInfoForLua", default_currId) then		-- 控制神秘碎片兑换是否开启
		-- UI最上方显示神秘碎片道具数量
		self.ui.m_pieceSprite:setSpriteFrame(CCLoadSprite:call("loadResource", CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(default_currId), "icon")..".png"))
		self.ui.m_pieceLabel:setString("0")
			self.ui.m_pieceLabel:setString(CC_CMDITOA(ToolController:call("getToolInfoForLua", default_currId):call("getCNT")))
		CCCommonUtilsForLua:call("setSpriteMaxSize",  self.ui.m_pieceSprite, 48, true)
		-- -- 调整其他资产道具数量的显示
		-- CCCommonUtilsForLua:call("setSpriteMaxSize",  self.ui.m_crystalSprite, 48, true)
		-- self.ui.m_goldSprite:setScale(0.98)
		-- self.ui.m_goldSprite:setPositionX(self.ui.m_goldSprite:getPositionX()-50)
		-- self.ui.m_crystalSprite:setPositionX(self.ui.m_crystalSprite:getPositionX()-75)
		-- self.ui.m_goldLabel:setPositionX(self.ui.m_goldLabel:getPositionX()-50)
		-- self.ui.m_crystalLabel:setPositionX(self.ui.m_crystalLabel:getPositionX()-105)
		self:makeSpaceForOtherCoin(3)
	else
		self.ui.m_pieceSprite:setVisible(false)
		self.ui.m_pieceLabel:setVisible(false)
	end

    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN then
		local im = ImperialScene:call("getInstance")
		if im == nil then
			return false
		end

		CCSafeNotificationCenter:call("postNotification", "msg_main_scence_savePos")
		im:call("setUnMoveScence", false)
		im:call("onMoveToBuildAndOpen", 400000000, 7)
	end

	--打开图鉴
	self.dressIntrFunOn = CCCommonUtilsForLua:isFunOpenByKey("dress_introduction") 
	if self.dressIntrFunOn then
		self.ui.m_sprDressIntr:setPositionY(35)
		self.ui.m_labelDressIntr:setString(getLang("9200270")) 
		if CCLoadSprite:call("getSF", "dressIntroduction.png") then
			self.ui.m_sprDressIntr:setSpriteFrame(CCLoadSprite:call("loadResource", "dressIntroduction.png"))
		end
	else
		self.ui.m_nodeDressIntr:setVisible(false)
	end

	local function setSpriteIcon( spr, icon)
		local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(icon)
		if sf and spr then
			spr:setSpriteFrame(sf)	
    	end
	end
	setSpriteIcon(self.ui.m_worldSpr, "icon_shop_world.png")
	setSpriteIcon(self.ui.m_citySpr, "icon_shop_castle.png")
	setSpriteIcon(self.ui.m_wardrobeSpr, "icon_shop_decorate.png")
	setSpriteIcon(self.ui.m_storeSpr, "ICON_fam_shop.png")
	setSpriteIcon(self.ui.m_sprDressIntr, "icon_shop_manual.png")
	if CCCommonUtilsForLua:isFunOpenByKey("skin_fetters") then
		setSpriteIcon(self.ui.m_sprFetters, "icon_fetter.png")
	end
	if self.ui.m_nodeFumo then
		if FuMoNewMgr.getInstance():getFuMoNewQuery():checkOpen() then
			self.ui.m_nodeFumo:setVisible(true)
			gNotifierCenter:listen(Events.OnSkinOneKeyEnchantNewBack, self.refreshNewFumoLevel, self)
			gNotifierCenter:listen(Events.OnSkinRebornDataBack, self.onSkinRebornDataBack, self)
			gNotifierCenter:listen(Events.OnFumoDataBack, self.refreshNewFumoLevel, self)
		else
			self.ui.m_nodeFumo:setVisible(false)
		end
	end
	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		self.ctl:reqSkinData()
	end

	self:handleAvatarV1Shop()

	if not SkinScaleMgrIns:isOpen() then
		self.ui.m_nodeSkinScale:setVisible(false)
	else
		SkinScaleMgrIns:reqData()
		local isFree,endFreeTime = require("game.activity.SkinScaleFree.SkinScaleFreeMgr").getInstance():checkInFreeTime()
		if isFree then
			-- self.ui.m_limitFreeTxt:setString(getLang('9461692')) --9461692=限时免费
			self.ui.m_limitFreeNode:setVisible(isFree)
			local delayTime = endFreeTime and endFreeTime-getTimeStamp() or 0
			local tAct = cc.Sequence:create(utils.getDelayAction( delayTime > 0 and delayTime or 1, function (  )
				self.ui.m_limitFreeNode:setVisible(false)
			end ))
			self:runAction(tAct)
		end		
	end
	return true
end

function AvatarViewEx:refreshNewFumoLevel()
	local curLvl = FuMoNewMgr.getInstance():getFuMoNewQuery():getCurLevel()
	curLvl = curLvl < 0 and 0 or curLvl
	self.ui.m_curFumoLevel:setString('Lv.' .. tostring(curLvl))
end

function AvatarViewEx:getAvatarV1MgrIns(  )
	local av1MgrIns = self.m_av1MgrIns
	if not av1MgrIns then
	    av1MgrIns = require('game.LiBao.AvatarShop.AvatarShopV1Mgr').getInstance()
	    self.m_av1MgrIns = av1MgrIns
	end
	return av1MgrIns
end

function AvatarViewEx:handleAvatarV1Shop(  )
	if not self.m_avatarSubObj and self:getAvatarV1MgrIns():isOpen() then
		self.ui.m_nodeTab:setVisible( false )

		self.page = PAGE_STORE 
		self:changeRoom()

		CCLoadSprite:call("loadDynamicResourceByName", 'AvatarShopV1_face')

		if CCCommonUtilsForLua:isFunOpenByKey("avatar_shop_level_limit") and FunBuildController:call("getMainCityLv") >= 5 then
			local tn = self:makeLeftVerticalIcon('AvatarShopV1_09.png',handler(self,self.onClickShopV1))
			local pa = self.ui.m_nodeDressIntr:getParent(  )
			pa:addChild(tn)

			local px,py = self.ui.m_nodeDressIntr:getPosition()
			tn:setPosition( cc.p(px,py - 160) )
		end


		local t = {
	        self.ui.m_crystalSprite,
	        self.ui.m_crystalLabel,
	        self.ui.m_goldSprite,
	        self.ui.m_goldLabel,
	        self.ui.m_pieceSprite,
	        self.ui.m_pieceLabel,
	    }

	    for _,v in ipairs(t) do
	        v:setVisible(false)
	    end

		-- self:call("setTitleName", getLang("151217"))
		local tn2 = cc.LabelTTF:create(getLang("151217"), "Helvetica", 24)
		self.ui.m_topNode:addChild(tn2);
		tn2:setPositionY( -40 )
	end
end

function AvatarViewEx:makeLeftVerticalIcon( icon_res, click_func )
	local tn = cc.Node:create()
	local btn = utils.makeControlBtn({nil,cc.size(60,60)},click_func)
	tn:addChild(btn)

	local sf = utils.getSafeSprite( 'BG_tubiaokuang01.png', 'blankFrame.png' )
	tn:addChild(sf)
	sf:setScale( 0.6 )

	local sf = utils.getSafeSprite( icon_res, 'blankFrame.png' )
	tn:addChild(sf)

	tn:setScale( 0.9 )
	return tn
end

function AvatarViewEx:onClickShopV1( pSender )
	-- if utils.delayClickBtn( pSender, 1 ) then
	-- 	return
	-- end
	self:closeSelf()
	require('game.LiBao.AvatarShop.AvatarShopV1Mgr').getInstance():showMainView()
end

function AvatarViewEx:storeHasNTags( n )
	n = n or 4
	return #(self.m_storeTags or {}) == n
end

function AvatarViewEx:handleStoreTop(  )
	if not self.m_avatarSubObj and self:getAvatarV1MgrIns():isOpen() then
		return
	end
	local aMgrIns = AvatarController:getInstance()
	local need_forthNode = self:storeHasNTags(4) or (self:storeHasNTags(3) and not CCCommonUtilsForLua:isFunOpenByKey("mysterypiece_page"))
	if need_forthNode then
		local forth_type = aMgrIns:findNot_Coin_Diamon_Mestery(self.m_storeTags)
		if forth_type then
			local forth_node = self.m_topForthNode
			if not forth_node then
				forth_node = self:createCoin(aMgrIns:avatarTypeToCurrId(forth_type))
				self.m_topForthNode = forth_node
				self.ui.m_topNode:addChild(forth_node)
			end
		end
	end

	local forth_node = self.m_topForthNode
	if forth_node and not self.m_hadAdjustSpace then
		self.m_hadAdjustSpace = true
		CCCommonUtilsForLua:call("setSpriteMaxSize",  forth_node.m_icon_spr, 48, true)
		if self:storeHasNTags(4) then
			forth_node:setPosition(cc.p(132,-42))
			forth_node.m_innerTxt:setPositionX(50)
			self:makeSpaceForOtherCoin(4)
		elseif self:storeHasNTags(3) then
			forth_node:setPosition(cc.p(82,-42))
			self:makeSpaceForOtherCoin(3)
		end
	end
end

function AvatarViewEx:makeSpaceForOtherCoin( coinNum )
	if coinNum == 3 then
		CCCommonUtilsForLua:call("setSpriteMaxSize",  self.ui.m_crystalSprite, 48, true)
		self.ui.m_goldSprite:setScale(0.98)

		local r = {
			{self.ui.m_goldSprite,-222},
			{self.ui.m_goldLabel,-126},
			{self.ui.m_crystalSprite,-23},
			{self.ui.m_crystalLabel,46},
		}
		for _,v in ipairs(r) do
			v[1]:setPositionX(v[2])
		end
	elseif coinNum == 4 then
		CCCommonUtilsForLua:call("setSpriteMaxSize",  self.ui.m_crystalSprite, 48, true)
		self.ui.m_goldSprite:setScale(0.98)
		local r = {
			{self.ui.m_goldSprite,-222},
			{self.ui.m_goldLabel,-126-20},
			{self.ui.m_crystalSprite,-23 - 40},
			{self.ui.m_crystalLabel,46 - 50},
			{self.ui.m_pieceSprite,100 - 50},
			{self.ui.m_pieceLabel,146 - 50},
		}
		for _,v in ipairs(r) do
			v[1]:setPositionX(v[2])
		end

	end
end

function AvatarViewEx:createCoin( itemId )
	local tn = cc.Node:create()
	tn:setAnchorPoint(cc.p(0,0.5))

	local icon_png = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(itemId), "icon")..".png"
	local icon_spr = utils.getSafeSprite(icon_png,"blankFrame.png")
	icon_spr:setAnchorPoint(cc.p(0,0.5))
	tn:addChild(icon_spr)
	tn.m_icon_spr = icon_spr

	local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
	cclog("createCoin ,,,, %s,%s,%s",itemId,not not tinfo, tinfo and tinfo:call("getCNT") or '0')
	local innerTxt = nil
    innerTxt = cc.LabelTTF:create(tostring(tinfo and tinfo:call("getCNT") or '0'), "Helvetica", 18)
    tn.m_innerTxt = innerTxt
    innerTxt:setColor(cc.c3b(212,166,111))
    innerTxt:setAnchorPoint(cc.p(0,0.5))
    innerTxt:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    innerTxt:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    innerTxt:setDimensions(cc.size(270,0))
    innerTxt:setPosition(cc.p(70,0))
    tn:addChild(innerTxt,2)
    tn.m_iconTxt = innerTxt

    return tn
end

function AvatarViewEx:getIdxInTable( v, t )
	for i,vv in ipairs(t) do
		if vv == v then
			return i
		end
	end
	return nil
end

-- 获取商店数据
function AvatarViewEx:generateStoreData(  )
	Dprint("AvatarViewEx:generateStoreData")
	---从本读取上次的选择存贮的数据
	
	
	local localStr = cc.UserDefault:getInstance():getStringForKey("AvatarViewEx_storeData", "")
	
	if self.page ~= PAGE_STORE and CCCommonUtilsForLua:isFunOpenByKey("dress_index") and localStr ~= ""then
		
		local json = require("CommonLib.dkjson")
		local storeData = json.decode(localStr)		
	    for k,v in pairs(storeData) do
	    	self.m_storeData[tonumber(k)] = v
	    end
    else
      	cc.UserDefault:getInstance():setStringForKey("AvatarViewEx_storeData", "")
    	self.m_storeData = AvatarController:getInstance():getAllATypeAndSellItemsInStore()
    end

	

	--崔家豪，老商城页签
	self.m_storeTags = {AvatarType_Diamond,AvatarType_MysteryPiece,AvatarType_ForthTag,AvatarType_Coin}
	if GlobalDataCtr.checkIsGreenServer() then
		self.m_storeTags = {AvatarType_Coin}
		if self.m_storeData[AvatarType_MysteryPiece] then
			table.insert(self.m_storeTags,AvatarType_MysteryPiece)
		end
	end
	-- self.m_storeTags = {}
	-- for i=AvatarType_Diamond,AvatarType_MAX - 1 do
	-- 	if not CCCommonUtilsForLua:isFunOpenByKey("mysterypiece_page") and i==AvatarType_MysteryPiece then
	-- 	elseif nil ~= self.m_storeData[i] then
	-- 		self.m_storeTags[#self.m_storeTags + 1] = i
	-- 	end
	-- end

	if #self.m_storeTags == 4 then
		if self.m_storeTags[4] == AvatarType_ForthTag then
			self.m_storeTags[4],self.m_storeTags[3] = self.m_storeTags[3],self.m_storeTags[4]
		end
	end

	--【Awen】备份所有商城数据
	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		if self.v_storeAllData == nil then
			self.v_storeAllData = clone(self.m_storeData)
		end
	end

	if nil == self.m_storeData[self.m_activeStoreTag] and #self.m_storeTags > 0 then
		self.m_activeStoreTag = self.m_storeTags[1]
	end

	for i=AvatarType_Castle,AvatarType_MAX - 1 do
		if self.ctl.storeActivityIdxTab[i] and self.m_storeData[i] then
			self.m_activeStoreIndexTable[i] = self:getIdxInTable(self.ctl.storeActivityIdxTab[i], self.m_storeData[i]) 
		end
	end

	for k,v in pairs(self.m_storeData) do
		local idx = self.m_activeStoreIndexTable[k]
		if nil == idx or idx > #v then
			self.m_activeStoreIndexTable[k] = nil
		end
	end

	self:handleStoreTop()
end

--将“永久”物品排在最前面
function AvatarViewEx:sortWardrobeDataByTag(tag)
	if tag == nil or self.m_wardrobeData[tag] == nil or #self.m_wardrobeData[tag] <= 1  then 
		return
	end

	local function isYongjiu(endTime)
		if endTime then
		  	return endTime == -1 or endTime > 1900000000
		else
			return false
		end
	end

	local function sort(a, b)
		if tag ~= AvatarType_None then
			if a.itemId < AvatarType_MAX or b.itemId < AvatarType_MAX then
				return a.itemId < b.itemId
			end
		end
		-- 将已标记的排在最前面
		local _aMark = tonumber(a.mark) or 0
		local _bMark = tonumber(b.mark) or 0
		if _aMark ~= _bMark then
			return _aMark > _bMark
		elseif isYongjiu(a.endTime) and not isYongjiu(b.endTime) then
			return true
		elseif ( isYongjiu(a.endTime) and isYongjiu(b.endTime) )
			or ( not isYongjiu(a.endTime) and not isYongjiu(b.endTime))
			then
			return a.itemId > b.itemId
		end
		return false
	end
	table.sort(self.m_wardrobeData[tag], sort)
end

function AvatarViewEx:sortAllWardrobeData()
	dump("sort all wardrobe data")
	for k, v in pairs(self.m_wardrobeData) do
		self:sortWardrobeDataByTag(k)
	end
end

function AvatarViewEx:getIdxInWardrobeTable( v, t )
	for i,vv in ipairs(t) do
		if vv.itemId == v then
			return i
		end
	end
	return nil
end


-- 获取装扮数据
function AvatarViewEx:generateWardrobeData( )
	self.m_wardrobeData = AvatarController:getInstance():getAllATypeAndItemsInWardrobe()
	-- dump(self.m_wardrobeData[100], "AvatarViewEx:generateWardrobeData")
	self:sortAllWardrobeData()
	
	local _startType = AvatarType_Castle
	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		_startType = AvatarType_None
	end

	if table_is_empty(self.m_wardrobeTags) then
		self.m_wardrobeTags = {}
		for i = _startType, AvatarType_MAX - 1 do
			if nil ~= self.m_wardrobeData[i] then
				if i == AvatarType_HeadFrame and not CCCommonUtilsForLua:isFunOpenByKey("lord_frame_show") then 
				else
					self.m_wardrobeTags[#self.m_wardrobeTags + 1] = i
				end
			end
		end
	end    

	--【Awen】备份所有装扮数据
	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		if self.v_wardrobeAllTags == nil then
			self.v_wardrobeAllTags = clone(self.m_wardrobeTags)
		end
	end	
    local localStr = cc.UserDefault:getInstance():getStringForKey("AvatarViewEx_wardrobeTags", "")
	if CCCommonUtilsForLua:isFunOpenByKey("dress_index")  and localStr ~= "" then			
		
		local json = require("CommonLib.dkjson")
		self.m_wardrobeTags = json.decode(localStr)		   
	        
	    
	else
	   cc.UserDefault:getInstance():setStringForKey("AvatarViewEx_wardrobeTags", "")
	end


	if nil == self.m_wardrobeData[self.m_activeWardrobeTag] and #self.m_wardrobeTags > 0 then
		self.m_activeWardrobeTag = self.m_wardrobeTags[1]
	end
	-- 正在穿着的
	for i = _startType, AvatarType_MAX - 1 do
		if self.ctl.wardrobeActivityIdxTab[i] and self.m_wardrobeData[i] then
			self.m_activeWardrobeIndexTable[i] = self:getIdxInWardrobeTable(self.ctl.wardrobeActivityIdxTab[i], self.m_wardrobeData[i]) 
		end
	end
	
	for k,v in pairs(self.m_wardrobeData) do
		local idx = self.m_activeWardrobeIndexTable[k]
		if nil == idx or idx > #v then
			self.m_activeWardrobeIndexTable[k] = nil
		end
	end
end

-- 同步所有的展示皮肤
function AvatarViewEx:synchronizeAllTmpSkins(page)
	Dprint('AvatarViewEx:synchronizeAllTmpSkins page', page)
 	if page == PAGE_STORE then
 		local atype = nil
 		-- for i,v in ipairs(self.m_storeTags) do
 		-- 依次遍历各类型（城堡、行军、聊天气泡等），实现各类皮肤的替换
 		-- local useDiamondCastle = false
 		-- 钻石商店的装扮覆盖同类装扮
 		for i=AvatarType_Castle,AvatarType_MAX do
 			if atype ~= i then
	 			if self.m_storeData[i] ~= nil and self.m_activeStoreIndexTable[i] ~= nil then
	 				local itemId = self.m_storeData[i][self.m_activeStoreIndexTable[i]]
	 				if not itemId or itemId == "" then 
	 					return 
	 				end
					local ainfo = AvatarController:call("getAvatarInfoByGoodsId", itemId)
					if not ainfo then 
						return 
					end
		 			CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(itemId)))
	 			else
	 				CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(i)))
	 			end
	 		end
 		end
 		if AvatarType_Diamond == self.m_activeStoreTag then
 			if not self.m_activeStoreIndexTable[AvatarType_Diamond] then
 				return  
 			end
			local itemId = self.m_storeData[AvatarType_Diamond][self.m_activeStoreIndexTable[AvatarType_Diamond]]
			if not itemId or itemId == "" then 
				return 
			end
			local ainfo = AvatarController:call("getAvatarInfoByGoodsId", itemId)
			if not ainfo then 
				return
			end
			atype = tonumber(ainfo:call('getAvatarType'))
	 		if AvatarType_Item == atype then
				local statusId = ainfo:call("getStatusId")
				
				local diamondItemId = CCCommonUtilsForLua:call("getPropById", tostring(statusId), "effectart") -- 礼盒，取其中的城堡装扮
				if diamondItemId and '' ~= diamondItemId then
					itemId = diamondItemId
				end
	 		end
 			CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(itemId)))
 		end
 	else
 		for i=AvatarType_Castle,AvatarType_MAX do
 			if self.m_wardrobeData[i] ~= nil and self.m_activeWardrobeIndexTable[i] ~= nil then
 				if self.m_activeWardrobeIndexTable[i] then 
 					local data = self.m_wardrobeData[i][self.m_activeWardrobeIndexTable[i]]
 					if data then 
	 					CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(data.itemId)))
	 				end
	 			end
 			else
 				CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(i)))
 			end
 		end
 	end
end 

function AvatarViewEx:refreshGridView(  )
	local ctl = AvatarController:getInstance()
	local unSeen = ctl:getUnSeenItemInStore(self.atype)
	if unSeen and 0 == #unSeen then -- first time entry
		ctl:markAsSeenByType(self.atype)
	end

	self.m_gridView:reloadData()
	if not self.ui.m_searchNode then
		return
	end
	if self.ui.m_searchNode:getScaleY() >= 1 and self.m_searchFunOn then
		self.m_gridView:setContentOffset(cc.p(0, self.ui.m_listNode:getContentSize().height - s_search_height - self.m_gridView:getContentSize().height))
	else
		self.m_gridView:setContentOffset(cc.p(0, self.ui.m_listNode:getContentSize().height - self.m_gridView:getContentSize().height))
	end
end

function AvatarViewEx:refreshTagTableView(  )
	self.m_tableView1:reloadData()
	local preve_px = self.m_preve_px
	 self.m_preve_px = nil
	self.m_tableView1:setContentOffset(cc.p(preve_px or 0, 0))
	if preve_px then
		self.m_tableView1:scrollViewDidScroll(self.m_tableView1)
	end
end

function AvatarViewEx:refreshView(  )
	Dprint('AvatarViewEx:refreshView', self.m_activeStoreTag, index)
	self:clearSearchList()
	self:refreshGridView()
	self:refreshTop()
	self:refreshTagTableView()
	self:synchronizeAllTmpSkins(self.page)
end

function AvatarViewEx:recordATypeShow( atype )
	if self.page == PAGE_WARDROBE then
		cc.UserDefault:getInstance():setBoolForKey("Avatar_atype_showed_" .. tostring(atype), true)
		cc.UserDefault:getInstance():flush()
	end
end

function AvatarViewEx:recordWardrobeItemIdShow( atype )
	if self.page == PAGE_WARDROBE then
		local data = self.m_wardrobeData[atype]
		if nil ~= data then
			for i,v in ipairs(data) do
				local tinfo = ToolController:call("getToolInfoForLua", v.itemId)
				if v.isInBag == true and tinfo then
					local tag = "Avatar_item_show_num_by_id_"
					tag = tag .. tostring(v.itemId)
					cc.UserDefault:getInstance():setIntegerForKey(tag, tinfo:call("getCNT"))
				end
			end
			cc.UserDefault:getInstance():flush()
			
		end
	end
end

function AvatarViewEx:checkTouchIndex( index )
	self.touchIndex = index
	if self.page == PAGE_STORE then
		if not self.m_activeStoreTag
			or not self.m_storeData[self.m_activeStoreTag] 
			or not self.m_storeData[self.m_activeStoreTag][index] then
			self.touchIndex = nil
		end
	else
		if not self.m_activeWardrobeTag 
			or not self.m_wardrobeData[self.m_activeWardrobeTag] 
			or not self.m_wardrobeData[self.m_activeWardrobeTag][index] then
			self.touchIndex = nil
		end
	end
end

function AvatarViewEx:reloadView( index )
	self:checkTouchIndex(index)
	local offset = self.m_gridView:getContentOffset()
	self.m_gridView:reloadData()
	if self.touchIndex and self.touchIndex > 3 then 
        self.m_gridView:setContentOffset(offset)
    end
end

function AvatarViewEx:onCellTouched( index )
	-- Dprint("AvatarViewEx:onCellTouched", self.m_activeStoreTag, index)
	self.touchedAvatarType = nil
	if self.page == PAGE_STORE then
		self.m_activeStoreIndexTable[self.m_activeStoreTag] = index
		local itemId = self.m_storeData[self.m_activeStoreTag][index]

 		if AvatarType_Diamond == self.m_activeStoreTag then
			local ainfo = AvatarController:call("getAvatarInfoByGoodsId", itemId)
			atype = tonumber(ainfo:call('getAvatarType'))
			self.touchedAvatarType = atype
	 		if AvatarType_Item == atype then
				local statusId = ainfo:call("getStatusId")
				local diamondItemId = CCCommonUtilsForLua:call("getPropById", tostring(statusId), "effectart") -- 礼盒，取其中的城堡装扮
				if diamondItemId and '' ~= diamondItemId then
					itemId = diamondItemId
				end
	 		end
	 	end

		CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(itemId)))
	else

		if  self.m_activeWardrobeTag == AvatarType_SkyCity_Skin then
			local itemId = self.m_wardrobeData[self.m_activeWardrobeTag][index].itemId
			self.m_activeWardrobeIndexTable[self.m_activeWardrobeTag] = index
			Dprint("")
			self.ui.m_pNodeSkyCityIcon:removeAllChildren()
			local name = self:getSkyCityName(itemId)
			local bgSpr = CCLoadSprite:createSprite(name)
			bgSpr:setScale(0.2)
			self.ui.m_pNodeSkyCityIcon:addChild(bgSpr)
		elseif self.m_activeWardrobeTag == AvatarType_None then 
			local itemId = self.m_wardrobeData[self.m_activeWardrobeTag][index].itemId
			local ainfo = AvatarController:call("getAvatarInfoByGoodsId", tonumber(itemId))

			
            local type =  itemId

			if tonumber(itemId) > AvatarType_MAX and ainfo then 
				type = ainfo:call("getAvatarType")
			end 
			
			self.currTouchType = type
			 
			local flag1 = ( self.currTouchType == AvatarType_SkyCity_Skin and self.oldTouchType ~= self.currTouchType)
			local flag2 = (self.oldTouchType == AvatarType_SkyCity_Skin and self.currTouchType ~= AvatarType_SkyCity_Skin) 

			if flag1 then 
				self:changeSkyCity(itemId)
			elseif flag2 then 
				self:refreshASCENE(true)
				CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(self.m_wardrobeData[self.m_activeWardrobeTag][index].itemId)))
			else 
				CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(self.m_wardrobeData[self.m_activeWardrobeTag][index].itemId)))
			end 
		

			self.oldTouchType = self.currTouchType
			self.m_activeWardrobeIndexTable[self.m_activeWardrobeTag] = index

		else 
			self.m_activeWardrobeIndexTable[self.m_activeWardrobeTag] = index
			CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(self.m_wardrobeData[self.m_activeWardrobeTag][index].itemId)))
		end 

	end
	self:refreshTop()
	self:reloadView(index)
end

function AvatarViewEx:onEnterFrame( ... )
	dump("AvatarViewEx:onEnterFrame+++")
	if not self.ctl:isStoreInitialized() then
		self.ctl:refreshSellItemsInStore()
		if self.ctl:isStoreInitialized() then
			self:generateStoreData()
			self:refreshView()
			if PAGE_STORE == self.page then
				CCSafeNotificationCenter:call("postNotification", "MSG_AVATARTAGCELL_TOUCHED", CCInteger:create(AvatarType_Diamond))
			end
		end
	end
end

function AvatarViewEx:refresIcon(atype, frame)
	if atype == 99 then
		self.ui.m_goldSprite:setScale(0.7)
		if self.ui.m_mysterypieceLabel then
			self.ui.m_mysterypieceLabel:setString(CC_CMDITOA(ToolController:call("getToolInfoForLua", 215206):call("getCNT")))
		end
	else
		self.ui.m_goldSprite:setScale(1.3)
		if self.ui.m_goldLabel then
			self.ui.m_goldLabel:setString(CC_CMDITOA(GlobalData:call("getPlayerInfo"):getProperty("gold")))
		end
	end
	self.ui.m_goldSprite:setDisplayFrame(frame)
	if self.ui.m_mysterypieceLabel then
		self.ui.m_mysterypieceLabel:setVisible(atype == 99)
	end
	if GlobalDataCtr.checkIsGreenServer() then
		self.ui.m_goldLabel:setVisible(atype == 119)
	end
end

function AvatarViewEx:onEnter(  )
	Dprint('AvatarViewEx:onEnter')

	local function refreshView_ ()
		self:refreshView()
	end
	runTimeDelayFunc(self, refreshView_, 0.2)

	local function onDataInit ()
		Dprint('AvatarViewEx onDataInit')
		self.ctl:refreshSellItemsInStore()
		self:generateStoreData()
		self:refreshView()
	end
	local handlerInit = self:registerHandler(onDataInit)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerInit, "MSG_AVATAR_INIT")

	local function onTagCellTouched( ref )
		-- self.touchIndex = nil
		local atype = ref:getValue()

		-- 如有必要 需要进行场景的切换
		if self.page == PAGE_WARDROBE then
			-- 同步一下wardrobe小红点显示
			self:recordATypeShow(self.m_activeWardrobeTag)
			self:recordWardrobeItemIdShow(self.m_activeWardrobeTag)
			self.m_activeWardrobeTag = atype 
		else
			self.m_activeStoreTag = atype
		end
		-- self:clearSearchList()
		self:refreshView()
	end
	local handler1 = self:registerHandler(onTagCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_AVATARTAGCELL_TOUCHED")

	
	local function refreshSelf( ref )
		if self.page ~= PAGE_WARDROBE then
			return
		end
		if self.m_activeWardrobeTag ~= 0  or  likeButtonClick == false  then
			self.m_activeWardrobeIndexTable[self.m_activeWardrobeTag] = nil
		end
		self.m_activeWardrobeIndexTable[self.m_activeWardrobeTag] = nil
		self.v_wardrobeAllTags = nil
		self:generateWardrobeData()
		self:refreshView()
		likeButtonClick = false
	end
	local handler2 = self:registerHandler(refreshSelf)

	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_AVATAR_ACTIVE_WARDROBE_STATUS_BACK")
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_AVATAR_STATUS_CANCEL_BACK")
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_AVATAR_ITEM_USE")

	local function refreshCrystal( ref )
		Dprint("refreshCrystal")
		self.ui.m_crystalLabel:setString(CC_CMDITOA(PlayerInfoController:getCrystalGold()))
	end

	local handler3 = self:registerHandler(refreshCrystal)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "MSG_REFRESH_CRYSTAL")

	local function refreshGold( ref )
		if CCCommonUtilsForLua:isFunOpenByKey("mysterypiece_page") then
			self.ui.m_pieceLabel:setString(CC_CMDITOA(ToolController:getToolCount(AvatarController:getInstance():getItemDefaultCurrId())))
		end

		if AvatarController:getInstance():has_AvatarType_ForthTag() and self.m_topForthNode then
			local currId = tonumber(AvatarController:getInstance():avatarTypeToCurrId(AvatarType_ForthTag))
			self.m_topForthNode.m_innerTxt:setString(CC_CMDITOA(ToolController:getToolCount(currId)))
		end
		Dprint("refreshGold")
		if self.ui.m_goldLabel then
			self.ui.m_goldLabel:setString(CC_CMDITOA(GlobalData:call("getPlayerInfo"):getProperty("gold")))
			if self.ui.m_mysterypieceLabel then
				self.ui.m_mysterypieceLabel:setString(CC_CMDITOA(ToolController:call("getToolInfoForLua", 215206):call("getCNT")))
			end
		end
		self:reloadView(self.touchIndex)
	end

	local handler4 = self:registerHandler(refreshGold)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, "msg.tool.change")
    registerScriptObserver(self, self.onConfirmBuy, "AvatarViewEx.confirmBuyItem")
	self:onEnterFrame()

	-- self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1.0, false)
    local scene = ImperialScene:call("getInstance")
    if scene then
    	local viewport = scene:call("getHFViewport")
    	local rect = viewport:call("getWorldBound")
    	rect.y = rect.y - self.ui.m_listNode:getContentSize().height
    	rect.height = rect.height + self.ui.m_listNode:getContentSize().height
    	viewport:call("setWorldBound", rect)
    end
	registerScriptObserver(self, self.onActiveAvatar, "MSG_AVATAR_ACTIVE_BACK_WITH_PARAM")
	registerScriptObserver(self, self.refreshView, "AvatarViewEx:refreshView")
end

function AvatarViewEx:onExit(  )
	dump("AvatarViewEx:onExit+++")
	-- self:getScheduler():unscheduleScriptEntry(self.entry)
	if self.page == PAGE_WARDROBE then
		-- 同步一下wardrobe小红点显示
		self:recordATypeShow(self.m_activeWardrobeTag)
		self:recordWardrobeItemIdShow(self.m_activeWardrobeTag)
	end

	-- body
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_AVATARTAGCELL_TOUCHED")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_AVATAR_ACTIVE_WARDROBE_STATUS_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_AVATAR_STATUS_CANCEL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_AVATAR_ITEM_USE")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_REFRESH_CRYSTAL")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "GOLDEXCHANGE_REFRESH_COMMAND")
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_AVATAR_INIT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "AvatarViewEx.confirmBuyItem")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.tool.change")
	-- 这个主要是通知各种城堡恢复原型
	for i=AvatarType_Castle,AvatarType_MAX - 1 do
		CCSafeNotificationCenter:call("postNotification", "msg.item.status.time.change", CCInteger:create(i))
	end
    
    local scene = ImperialScene:call("getInstance")
    if scene then
    	scene:configHFViewPort()
    end
    unregisterScriptObserver(self, "MSG_AVATAR_ACTIVE_BACK_WITH_PARAM")
    unregisterScriptObserver(self, "AvatarViewEx:refreshView")
    if self.curUseItemId then 
    	self.curUseItemId = nil
    	DressIntroductionController:pullFuMoSkills()
    end
end

function AvatarViewEx:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
 -- "AvatarViewEx:onActiveAvatar+++" 
 --     "_cok_"          = "635674000
 --     "effectState" = {
 --         "509171"    = "1537240534
 --         "startTime" = "1536635879
 --     }
 --     "enchant_skills" = {
 --         "509171" = {
 --             "1230" = "2"
 --         }
 --     }
 --     "endTime"        = "153724053
 --     "m_status"       = "0"
 --     "oldStatus"      = "500540"
 --     "statusId"       = "509171"
 -- }
function AvatarViewEx:onActiveAvatar( dict )
	-- dump(dictToLuaTable(dict), "AvatarViewEx:onActiveAvatar+++",10)
	if not dict then return end
	local enchant_skills = dict:objectForKey("enchant_skills")
	if enchant_skills and not FuMoNewMgr.getInstance():getFuMoNewQuery():checkOpen() then 
		local tblSkills = dictToLuaTable(enchant_skills)
		DressIntroductionController:processFuMoSkills(tblSkills)
	end
end

function AvatarViewEx:onConfirmBuy (ref)
	--没有被调用
    Dprint('avatar buy item', self.sellitemid)
    local sellItemInfo = AvatarController:getInstance().avatarShopConfig[self.sellitemid]
	-- local sellItemInfo = ToolController:call("getSellItemInfoBySellId", self.sellitemid)
	if nil == sellItemInfo then
		return
	end
	local value1 = tonumber(sellItemInfo.value1)
    local tbl = dictToLuaTable(ref)
	ToolController:call("shopBuyTool", sellItemInfo.id, tbl.count, tbl.count * value1)
end

function AvatarViewEx:getCurrenItemId(  )
	if self.page == PAGE_STORE then
		if nil == self.m_storeData[self.m_activeStoreTag] or nil == self.m_activeStoreIndexTable[self.m_activeStoreTag] then
			return self.m_activeStoreTag
		end
		return self.m_storeData[self.m_activeStoreTag][self.m_activeStoreIndexTable[self.m_activeStoreTag]]
	else
		if nil == self.m_wardrobeData[self.m_activeWardrobeTag] or nil == self.m_activeWardrobeIndexTable[self.m_activeWardrobeTag] then
			return self.m_activeWardrobeTag
		end
		return self.m_wardrobeData[self.m_activeWardrobeTag][self.m_activeWardrobeIndexTable[self.m_activeWardrobeTag]].itemId
	end
end

function AvatarViewEx:refreshButtonSpr( )
	if self.scene == SCENE_WORLD then
		self.ui.m_worldSpr:setVisible(false)
		self.ui.m_citySpr:setVisible(true)
		self.m_impTouchHandler:call("setASCENE", SCENE_WORLD)
		-- 151437=城堡
		self.ui.m_label5:setString(getLang("151437"))
	else
		self.ui.m_worldSpr:setVisible(true)
		self.ui.m_citySpr:setVisible(false)
		self.m_impTouchHandler:call("setASCENE", SCENE_IMPERIAL)
		-- 139503=世界
		self.ui.m_label5:setString(getLang("139503"))
	end

	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		-- self.ui.m_nodeUseAll:setVisible(self.page ~= PAGE_STORE)
		self.ui.m_btnDress:setEnabled(self.page == PAGE_STORE)
		self.ui.m_btnShop:setEnabled(self.page ~= PAGE_STORE)
	else
		if self.page == PAGE_STORE then
			self.ui.m_storeSpr:setVisible(false)
			self.ui.m_wardrobeSpr:setVisible(true)
			self.ui.m_label6:setString(getLang("111901"))	--111901=去装扮
			self:call("setTitleName", getLang("111900"))	--111900=去购买
		else
			self.ui.m_storeSpr:setVisible(true)
			self.ui.m_wardrobeSpr:setVisible(false)
			self.ui.m_label6:setString(getLang("111900"))
			self:call("setTitleName", getLang("111901"))
		end
	end
end

function AvatarViewEx:refreshTop(  )
	-- Dprint("AvatarViewEx:refreshTop")
	self:refreshButtonSpr()
	self.ui.m_noLabel:setString("")
	local itemId = self:getCurrenItemId()
	-- Dprint("currentItemId ", itemId)
	local ainfo = AvatarController:call("getAvatarInfoByGoodsId", itemId)
	-- 经典ainfo为nil
	self.m_civPreviewNode:removeAllChildren()
	if self.page == PAGE_STORE then
		if ainfo and AvatarType_Civ == ainfo:call("getAvatarType") then
			self:refreshCivPreview(ainfo)
		end
	else
		-- 162022=使用
		-- CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("162022"))
		if #self.m_wardrobeTags == 0 then
			-- 衣柜里没有皮肤
			-- self.m_lineNode:setVisible(false)
			self.ui.m_noLabel:setString(getLang("137941"))
		else
			local t = self.m_wardrobeData[self.m_activeWardrobeTag]
			if #t == 0 then
				-- 衣柜里没有皮肤
				-- self.m_lineNode:setVisible(false)
				self.ui.m_noLabel:setString(getLang("137941"))
			else
				if not self.m_activeWardrobeIndexTable[self.m_activeWardrobeTag] then 
                    
					
					if self.tmpActiveWardrobeTag ~= self.m_activeWardrobeTag then
						self:refreshASCENE()
						self.tmpActiveWardrobeTag  = self.m_activeWardrobeTag
					end  
					
					return 
				end

			end
		end
		if AvatarType_Civ == self.m_activeWardrobeTag then
			self:refreshCivPreview(ainfo)
		end
	end
    
	
	
	if self.tmpActiveWardrobeTag ~=  self.m_activeWardrobeTag then 
		self:refreshASCENE(self.tmpActiveWardrobeTag == AvatarType_SkyCity_Skin
		and self.m_activeWardrobeTag ~= AvatarType_SkyCity_Skin)
		self.tmpActiveWardrobeTag = self.m_activeWardrobeTag
		self:onEnterFrame()
	end 

   

	
end

function AvatarViewEx:refreshCivPreview(ainfo)
	-- dump("AvatarViewEx:refreshCivPreview+++")
	local civ = tostring(GlobalData:call("getPlayerInfo"):call("getCivilizationType")) -- default
	if ainfo then
		local statusId = ainfo:call("getStatusId")
		civ = CCCommonUtilsForLua:call("getPropById", tostring(statusId), "civilization_skin")
	end
	Dprint("civilization_skin ", civ)

    local m_xmlData = CCCommonUtilsForLua:getGroupByKey("civilization")
    if not m_xmlData then
        Dprint("AvatarViewEx m_xmlData error !")
        return nil
    end
    local civCfg
    for k,v in pairs(m_xmlData) do
    	if v.type == civ then
    		civCfg = v
    		break
    	end
    end
    dump(civCfg, 'civCfg')
    if not civCfg then
    	return
    end

    local iconTbl = string.split(civCfg.unlock_icon , "|")
    local img = iconTbl[2] .. ".png"
    -- dump(img,"img+++")
    local spr = CCLoadSprite:call("createSprite", img)
    local posx,posy = 0,100
    spr:setScale(1.6)
    if CCCommonUtilsForLua:call("isIosAndroidPad") then 
    	posy = -130
    end
    spr:setPosition(posx, posy)
	self.m_civPreviewNode:addChild(spr)
end

function AvatarViewEx:onTouchBegan( x, y )
	if not self:getParent(  ):isVisible(  ) then
		return false
	end

	self.startTouchPt = cc.p(x, y)
	self.ui.m_sceneNode:setScale(1)
	self.ui.m_nodeDressIntr:setScale(1)
	if isTouchInside(self.ui.m_sceneNode, x, y) then
		self.ui.m_sceneNode:setScale(1.2)
		return true
	end

	if not CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		self.ui.m_roomNode:setScale(1)
		if isTouchInside(self.ui.m_roomNode, x, y) then
			self.ui.m_roomNode:setScale(1.2)
			return true
		end
	end
	if isTouchInside(self.ui.m_nodeDressIntr, x, y) then
		self.ui.m_nodeDressIntr:setScale(1.2)
		return true
	end

	--【Awen】皮肤羁绊 
	if CCCommonUtilsForLua:isFunOpenByKey("skin_fetters") then
		self.ui.m_nodeFetters:setScale(1)
		if isTouchInside(self.ui.m_nodeFetters, x, y) then
			self.ui.m_nodeFetters:setScale(1.2)
			return true
		end
	end
	return true
end

function AvatarViewEx:onTouchEnded( x, y )
	Dprint("vatarView:onTouchBegan")
	self.ui.m_sceneNode:setScale(1)
	self.ui.m_nodeDressIntr:setScale(1)
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis then
		return
	end
	if isTouchInside(self.ui.m_sceneNode, x, y) then
		self:changeASCENE()
		return
	end

	if not CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		self.ui.m_roomNode:setScale(1)
		if isTouchInside(self.ui.m_roomNode, x, y) then
			self:changeRoom()
			return
		end
	end

	--【Awen】皮肤羁绊 
	if CCCommonUtilsForLua:isFunOpenByKey("skin_fetters") then
		self.ui.m_nodeFetters:setScale(1)
		if isTouchInside(self.ui.m_nodeFetters, x, y) then
			local view = Drequire("game.avatar.AvatarFetterView").create()
        	PopupViewController:addPopupInView(view)
			return true
		end
	end

	if isTouchInside(self.ui.m_crystalSprite, x, y) then 
	 --    self:call("closeSelf")
		-- CCCommonUtilsForLua.jumpToTarget(9, 9990500)
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
		PopupViewController:call("addPopupView", view)
	end
	if self.dressIntrFunOn and isTouchInside(self.ui.m_nodeDressIntr, x, y) then
		local view = Drequire("game.DressIntroduction.DressIntroductionView"):create()
        PopupViewController:addPopupInView(view)
		return
	end
end

-- 点击装扮/商城
function AvatarViewEx:onClickBtnTab()
	self:changeRoom()
end

-- 点击全部使用
function AvatarViewEx:onClickBtnUseAll()
	local saveTime = atoi(cc.UserDefault:getInstance():getStringForKey("SKIN_SCALE_CHANGE_CONFIRM", ""))
	local curTime = getTimeStamp()
	if curTime < saveTime 
	or not SkinScaleMgrIns:checkIsAllMatchStatus()
	or not self:isNeedScaleComfirm() then
		self:onUseAllChoose()
	else
		local function callback()
			self:onUseAllChoose()
			SkinScaleMgrIns:clearSkinScales()
		end
		local params = {strTip = getLang("52092118"), 
		strCheckIsNotShowToday = "SKIN_SCALE_CHANGE_CONFIRM",
		onOkChkCallback = callback}
		local view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureConfirm"):create(params)
		PopupViewController:addPopupView(view)
	end 
end

function AvatarViewEx:isNeedScaleComfirm()
	if table.isNilOrEmpty(self.m_activeWardrobeIndexTable) then
		return false
	end
	for k,v in pairs(self.m_activeWardrobeIndexTable) do
		local _data = self.m_wardrobeData[k][v]
		if not _data then 
			return false
		end
		local atype = _data.tag
		if SkinScaleMgrIns:checkIsSkinScaleType(atype) then
			return true
		end
	end
	return false
end

function AvatarViewEx:onUseAllChoose()
	local _statusList = {}
	for k,v in pairs(self.m_activeWardrobeIndexTable or {}) do
		local _data = self.m_wardrobeData[k][v]
		Dprint("AvatarViewEx:onClickBtnUseAll 1 ", k,v,_data.isInBag,_data.itemId,_data.endTime)
		if _data.isInBag then
			Dprint("AvatarViewEx:onClickBtnUseAll useTool", _data.itemId)
			ToolController:call("useTool", _data.itemId, 1, true, false)
		else
			if _data.endTime > 0 and _data.endTime < GlobalData:call("getWorldTime") then
				return
			end
			if _data.itemId < AvatarType_MAX then
				AvatarController:call("startCancelAvatar", _data.itemId)
				local actStatus = AvatarController:call("getActiveStatusByType", k)
				if actStatus > 0 then 
					DressIntroductionController:rmFuMoSkills(tostring(actStatus))
				end
			else
				local _ainfo = AvatarController:call("getAvatarInfoByGoodsId", _data.itemId)
				if _ainfo then
					local _selStatusId = _ainfo:call("getStatusId")
					local _actStatusId = AvatarController:call("getActiveStatusByType", k)
					Dprint("AvatarViewEx:onClickBtnUseAll 2 ",_selStatusId)
					if _selStatusId and _selStatusId ~= _actStatusId then
						table.insert(_statusList, _selStatusId)
					end
				end
			end
		end
	end
	
	local _statusIds = ''
	for i=1, #_statusList do
		_statusIds = _statusIds .. _statusList[i]
		if i < #_statusList then
			_statusIds = _statusIds .. ';'
		end
	end
	Dprint("AvatarViewEx:onClickBtnUseAll", _statusIds)
	if string.len(_statusIds) > 0 then
		self.ctl:reqBatchActive(_statusIds)
	end
end

-- 点击索引按钮
function AvatarViewEx:onClickBtnIndex()
	if self.page == PAGE_WARDROBE then
		-- 激活“全部”页签
		local _newAType = AvatarType_None
		if self.m_activeWardrobeIndexTable then
			local activeIndex = self.m_activeWardrobeIndexTable[_newAType]
			if activeIndex then
				if not self.m_wardrobeData[_newAType] or not self.m_wardrobeData[_newAType][activeIndex] then
					dump(index,"error, no wardrobe item index found2306+++")
				else
					self.touchIndex = activeIndex 
				end
			end
		end
		self.touchedAvatarType = self.touchedAvatarType or _newAType
		CCSafeNotificationCenter:call("postNotification", "MSG_AVATARTAGCELL_TOUCHED", CCInteger:create(_newAType))

		local view = Drequire("game.avatar.AvatarWardrobeIndexView").create(self, 1)
		PopupViewController:call("addPopupView", view)
	else
		local view = Drequire("game.avatar.AvataStoreIndexView").create(self, 2)
		PopupViewController:call("addPopupView", view)
	end
end

function AvatarViewEx:getAvatarType ()
	if self.page == PAGE_STORE then
		return self.m_activeStoreTag
	end
	return self.m_activeWardrobeTag
end

function AvatarViewEx:changeRoom(  )
	Dprint("AvatarViewEx:changeRoom")
	if self.page == PAGE_STORE then
		self.page = PAGE_WARDROBE
		self:generateWardrobeData()
	else
		-- 同步一下wardrobe小红点显示
		self:recordATypeShow(self.m_activeWardrobeTag)
		self:recordWardrobeItemIdShow(self.m_activeWardrobeTag)
		self.page = PAGE_STORE
	end

	self:refreshView()
end

-- 2019-10-16 hyp
function AvatarViewEx:changeToWardrobe()
	self.page = PAGE_WARDROBE
	self:generateWardrobeData()
	self:refreshView()
end


-- 刷新顶部的
function AvatarViewEx:refreshASCENE (forceChagen)
	local itemId = self:getCurrenItemId()
	local ainfo = AvatarController:call("getAvatarInfoByGoodsId", itemId)
	-- 默认采用页签的类型
	local atype = self:getAvatarType()
	if ainfo then
		-- 对于钻石商城，要采用cell的类型
		atype = ainfo:call('getAvatarType')
	end
   
    
	if self.scene == SCENE_IMPERIAL then
		if atype == AvatarType_March 
			or atype == AvatarType_ChatBg 
			or atype == AvatarType_Nameplate 
			or atype == AvatarType_CastleEffect
			or atype == AvatarType_Wings
			or atype == AvatarType_CivFort
			or atype == AvatarType_Aura
			or atype == AvatarType_Title
			or forceChagen
			then
			self:changeASCENE()
		elseif atype == AvatarType_SkyCity_Skin then 
			self:changeSkyCity(itemId)
		end
	else
		if atype == AvatarType_Ground 
			or atype == AvatarType_InnerCastle
			or forceChagen
		then
			self:changeASCENE()
		elseif atype == AvatarType_SkyCity_Skin then 
			self:changeSkyCity(itemId)
		
		end
	end
end

function AvatarViewEx:getSkyCityName( itemId  )
	local ainfo = AvatarController:call("getAvatarInfoByGoodsId", tonumber(itemId))
    if ainfo  and  tonumber(itemId) > AvatarType_MAX then
		local statusId = ainfo:call("getStatusId")
		--"Sky_CarnivalIsland_face|-13|0" overlap="2"
		local res = CCCommonUtilsForLua:call("getPropById", tostring(statusId), "effectart") 
		local str = CCCommonUtilsForLua:call("getPropById", tostring(statusId), "addPic") 

		CCLoadSprite:call("loadDynamicResourceByName",res)

		if str ~= "" then 
			local arr = string.split(str, "|")
			return arr[1]..".png"
		end 
	else 
		return "SC_IC_bg.png"
	end
	return "SC_IC_bg.png"
end 
function AvatarViewEx:changeSkyCity( itemId  )
	if self.m_isChangingScene then
		return
	end

	self.ui.m_nodeWorld:setVisible(false)
	self.ui.m_nodeSkyCity:setVisible(true)

	if (self.page == PAGE_STORE and AvatarType_Civ == self.m_activeStoreTag) or
	   (self.page == PAGE_WARDROBE and AvatarType_Civ == self.m_activeWardrobeTag) then
		return
	end

	self.ui.m_nodeCloud:removeAllChildren()
    self.ui.m_pNodeSkyCityIcon:removeAllChildren()
	local function addCloudAndFadeIn(  )
		Dprint("AvatarViewEx:changeASCENE addCloudAndFadeIn")
		local winsize = cc.Director:getInstance():getIFWinSize()
		local aniNode = CCBReaderLoad("CloudLua", cc.CCBProxy:create(), self)
		aniNode:setPosition(winsize.width * 0.5, winsize.height * 0.5)
		self.ui.m_nodeCloud:addChild(aniNode)
		local animationManager = ccb["cloud"]["mAnimationManager"]
		animationManager:runAnimationsForSequenceNamed("FadeIn")
	end

	
	
	local function switchScene(  )
		local iconSpr = CCLoadSprite:createSprite("avatar_skyCity_bg.png")
	--	iconSpr:setPositionY(-300)
	    local size = iconSpr:getContentSize()
		iconSpr:setPosition(ccp(size.width/2,size.height/2))
	    self.ui.m_nodeSkyCityBg:removeAllChildren()
		self.ui.m_nodeSkyCityBg:addChild(iconSpr)

		local ainfo = AvatarController:call("getAvatarInfoByGoodsId", itemId)
	-- 默认采用页签的类型
		local atype = self:getAvatarType()
		local name = self:getSkyCityName(itemId)
		local bgSpr = CCLoadSprite:createSprite(name)
		bgSpr:setScale(0.2)
		self.ui.m_pNodeSkyCityIcon:addChild(bgSpr)
		-- if ainfo  and itemId > AvatarType_MAX then
		-- 	local iconStr = CCCommonUtilsForLua:call("getIcon", tostring(itemId), CCLoadSpriteType.CCLoadSpriteType_GOODS)
		-- 	local iconSpr = CCLoadSprite:createSprite(iconStr)
		-- 	iconSpr:setScale(0.6)
		-- 	self.ui.m_pNodeSkyCityIcon:addChild(iconSpr)
		-- 	Dprint("")
		-- else 
		-- 	local iconSpr = CCLoadSprite:createSprite("SC_IC_bg.png")
		-- 	iconSpr:setScale(0.6)
		-- 	self.ui.m_pNodeSkyCityIcon:addChild(iconSpr)
		-- end
	end

	local function removeWorld(  )
		Dprint("AvatarViewEx:changeASCENE removeWorld")
		--self.ui.m_nodeWorld:removeAllChildren()
	end

	local function cloudeFadeOut(  )
		Dprint("AvatarViewEx:changeASCENE cloudeFadeOut")
		ccb["cloud"]["mAnimationManager"]:runAnimationsForSequenceNamed("FadeOut")
	end

	local function removeCloud(  )
		Dprint("AvatarViewEx:changeASCENE removeCloud")
		self.ui.m_nodeCloud:removeAllChildren()
		self.m_isChangingScene = false
	end

	self.m_isChangingScene = true



	local sequence = cc.Sequence:create(cc.CallFunc:create(addCloudAndFadeIn), 
		cc.DelayTime:create(10 * 0.17),
		cc.CallFunc:create(switchScene),
		cc.CallFunc:create(cloudeFadeOut),
		cc.DelayTime:create(0.17),
		cc.DelayTime:create(0.17),
		cc.CallFunc:create(removeCloud)
		)
	self:runAction(sequence)
end

function AvatarViewEx:changeASCENE(  )
	if self.m_isChangingScene then
		return
	end

	self.ui.m_nodeWorld:setVisible(true)
	self.ui.m_nodeSkyCity:setVisible(false)

	if (self.page == PAGE_STORE and AvatarType_Civ == self.m_activeStoreTag) or
	   (self.page == PAGE_WARDROBE and AvatarType_Civ == self.m_activeWardrobeTag) then
		return
	end
	
	self.ui.m_nodeCloud:removeAllChildren()
	
	local function addCloudAndFadeIn(  )
		Dprint("AvatarViewEx:changeASCENE addCloudAndFadeIn")
		local winsize = cc.Director:getInstance():getIFWinSize()
		local aniNode = CCBReaderLoad("CloudLua", cc.CCBProxy:create(), self)
		aniNode:setPosition(winsize.width * 0.5, winsize.height * 0.5)
		self.ui.m_nodeCloud:addChild(aniNode)
		local animationManager = ccb["cloud"]["mAnimationManager"]
		animationManager:runAnimationsForSequenceNamed("FadeIn")
	end

	local function addWorld(  )
		Dprint("AvatarViewEx:changeASCENE addWorld")
		local arr = CCArray:create()
		if self.page == PAGE_STORE then
			for k,v in pairs(self.m_activeStoreIndexTable) do
				local itemId = self.m_storeData[k][v]
				arr:addObject(CCInteger:create(tonumber(itemId)))
			end
		else
			for k,v in pairs(self.m_activeWardrobeIndexTable) do
				local data = self.m_wardrobeData[k][v]
				if data then
					arr:addObject(CCInteger:create(tonumber(data.itemId)))
				end
			end
		end
		local world = VirtualWorld:call("createForLua", arr)
		if nil ~= world then
			world:call("showLensStretching", 0.8, 0)
			--崔家豪，替换背景
			if self.page == PAGE_STORE and AvatarController:getInstance():isFunOpenSkinMall() then
				local bgNode = world:call("getBgNode")
				bgNode:removeAllChildren()
				local iconSpr = CCLoadSprite:createSprite("zhuangbanshangcheng_bg.png")
				bgNode:addChild(iconSpr)
				iconSpr:setPositionY(-300)
			end
			world:setPositionY(-480)
			self.ui.m_nodeWorld:addChild(world)
			Dprint("AvatarViewEx:changeASCENE", self.ui.m_nodeWorld:getPositionX(), self.ui.m_nodeWorld:getPositionY())
		end
	end

	local function switchScene(  )
		Dprint("AvatarViewEx:changeASCENE switchScene")
		if self.scene == SCENE_IMPERIAL then
			self.scene = SCENE_WORLD 
			self.ui.m_worldSpr:setVisible(false)
			self.ui.m_citySpr:setVisible(true)
			self.m_impTouchHandler:call("setASCENE", SCENE_WORLD)
			-- 151437=城堡
			self.ui.m_label5:setString(getLang("151437"))
		else
			self.scene = SCENE_IMPERIAL
			self.ui.m_worldSpr:setVisible(true)
			self.ui.m_citySpr:setVisible(false)
			self.m_impTouchHandler:call("setASCENE", SCENE_IMPERIAL)
			-- -- 139503=世界
			self.ui.m_label5:setString(getLang("139503"))
		end
		local param = tostring((self.touchedAvatarType or 0))
		CCSafeNotificationCenter:call("postNotification", "MSG_AVATAR_VIEW_SWITCH_SCENE", CCString:create(param))
	end

	local function removeWorld(  )
		Dprint("AvatarViewEx:changeASCENE removeWorld")
		self.ui.m_nodeWorld:removeAllChildren()
	end

	local function cloudeFadeOut(  )
		Dprint("AvatarViewEx:changeASCENE cloudeFadeOut")
		ccb["cloud"]["mAnimationManager"]:runAnimationsForSequenceNamed("FadeOut")
	end

	local function removeCloud(  )
		Dprint("AvatarViewEx:changeASCENE removeCloud")
		self.ui.m_nodeCloud:removeAllChildren()
		self.m_isChangingScene = false
	end

	self.m_isChangingScene = true

	local worldChange = cc.CallFunc:create(addWorld)
	if self.scene == SCENE_WORLD then
		worldChange = cc.CallFunc:create(removeWorld)
	end

	local sequence = cc.Sequence:create(cc.CallFunc:create(addCloudAndFadeIn), 
		cc.DelayTime:create(10 * 0.17),
		worldChange,
		cc.CallFunc:create(switchScene),
		cc.CallFunc:create(cloudeFadeOut),
		cc.DelayTime:create(0.17),
		cc.DelayTime:create(0.17),
		cc.CallFunc:create(removeCloud)
		)
	self:runAction(sequence)
end

function AvatarViewEx:getCurShowData(  )
	-- dump(self.m_storeData,"self.m_storeData+++")
	-- dump(self.m_wardrobeData,"self.m_wardrobeData+++")
	local data = nil
	if self.page == PAGE_STORE then
		data = self.m_storeData[self.m_activeStoreTag]
	else
		data = self.m_wardrobeData[self.m_activeWardrobeTag]
	end
	return data or {}
end

function AvatarViewEx:cellSizeForTableMain( view, idxx )
	if self.touchIndex and idxx then
		local row1 = idxx+1
		local row2 = math.ceil(self.touchIndex/3)
		if row1 == row2 then
			return 639, 495
		end
	end
	return 600, 195
end

function AvatarViewEx:tableCellAtIndexMain( view, idx )
	if not idx then 
		return 
	end

	local idx1 = 3*idx + 1
	local idx2 = idx1 + 1
	local idx3 = idx2 + 1

	local data = self:getDataList()
	if (idx1 > #data) then
		return nil
	end
	if (idx2 > #data) then
		idx2 = nil
	end
	if (idx3 > #data) then
		idx3 = nil
	end

	local bigCell = false
	if self.touchIndex then
		if idx1 then 
			local row1 = math.ceil(idx1/3)
			local row2 = math.ceil(self.touchIndex/3)
			if row1 == row2 then
				bigCell = true
			end
		end
	end
		
	local cell = view:dequeueCell()
	if (cell) then
		cell:setData(idx1,idx2,idx3)
	else
		cell = AvatarCell.new(idx1,idx2,idx3, self, self.ui.m_listNode)
	end
	cell:showBottomNode(bigCell)
	return cell
end

function AvatarViewEx:numberOfCellsInTableViewMain( view )
	local data = self:getDataList()
	if nil == data then
		return 0
	end
	return math.ceil(#data / 3.0)
end

--tab
function AvatarViewEx:cellSizeForTable(view, idx)
    if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") and self.page == PAGE_STORE then
		return 181, 82
	end
	return 141, 82
end

--tab
-- "self.m_storeTags+++" = {
--     1 = 99
--     2 = 100
--     3 = 119
-- }

-- "self.m_wardrobeTags+++" = {
--     1 = 100
--     2 = 101
--     3 = 103
--     4 = 104
--     5 = 110
-- }

-- AvatarType_None = 0
-- AvatarType_Diamond = 98 --//钻石购买的
-- AvatarType_MysteryPiece = 99 -- //神秘礼盒碎片购买的
-- AvatarType_Castle = 100 --//城堡皮肤 包括内城和外城
-- AvatarType_March = 101 --// 行军皮肤
-- AvatarType_Ground = 102  --// 主城地表皮肤
-- AvatarType_ChatBg = 103 --// 聊天气泡
-- AvatarType_Nameplate = 104 --// 铭牌
-- AvatarType_CastleBubble = 105 --// 城堡上冒气泡
-- AvatarType_Protect = 106 --// 保护罩
-- AvatarType_HEHEHE = 107 -- 被莫名其妙占着了
-- AvatarType_CastleEffect = 108 --// 城堡上冒特效  和 105很像
-- AvatarType_Wings = 109  --// 翅膀
-- AvatarType_Civ = 110  --// 文明
-- AvatarType_CivFort = 114  --// 文明堡垒皮肤
-- AvatarType_HeadFrame = 115 -- // 头像框
-- AvatarType_Aura = 116, //光环
-- AvatarType_Coin = 119 -- //金币购买的
-- AvatarType_Item = 199
-- AvatarType_MAX = 200
function AvatarViewEx:tableCellAtIndex(view, idx)
	local avtar_ctrl = AvatarController:getInstance()
	if not self.initTagsPic then 
		self.initTagsPic = true
		self.tagsPic = {}
		self.tagsPic[AvatarType_None]={icon = "dresstype_all.png", dialog = "9200263"}	--9200263=全部
		self.tagsPic[AvatarType_Diamond]={icon = "diamond.png",dialog = ""}
		self.tagsPic[AvatarType_MysteryPiece]={icon = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(avtar_ctrl:getItemDefaultCurrId()), "icon")..".png", dialog = ""}
		self.tagsPic[AvatarType_Castle]={icon = "dresstype_castle.png",dialog = "9200264"}	--9200264=城堡
		self.tagsPic[AvatarType_March]={icon = "dresstype_queue.png",dialog = "9200267"}	--9200267=队列
		self.tagsPic[AvatarType_Ground]={icon = "city.png",dialog = "101482"}				--101482=装扮
		self.tagsPic[AvatarType_ChatBg]={icon = "dresstype_bubble.png",dialog = "9200268"}	--9200268=气泡
		self.tagsPic[AvatarType_Nameplate]={icon = "dresstype_nameplate.png",dialog = "9200269"}--9200269=铭牌
		self.tagsPic[AvatarType_CastleEffect]={icon = "dresstype_effect.png",dialog = "9200266"}--9200266=特效
		self.tagsPic[AvatarType_Wings]={icon = "dresstype_wing.png",dialog = "9200265"}		--9200265=翅膀
		self.tagsPic[AvatarType_Civ]={icon = "dresstype_castle.png",dialog = "9200264"}		--9200264=城堡
		self.tagsPic[AvatarType_CivFort]={icon = "dresstype_fortress.png",dialog = "310000"}	--310000=文明堡垒
		self.tagsPic[AvatarType_HeadFrame]={icon = "dresstype_headframe.png", dialog = "182071"}--182071=头像框
		self.tagsPic[AvatarType_Aura]={icon = "dresstype_guanghuan.png", dialog = "9442010"}	--9442010=光环
		self.tagsPic[AvatarType_TeleportEffect]={icon = "dresstype_teleport.png",dialog = "52512248", fun_on="add_move_city_avatar"}--52512248=迁城特效
		self.tagsPic[AvatarType_Coin]={icon = "ui_gold.png",dialog = ""}
		self.tagsPic[AvatarType_Title] = {icon = "dresstype_title.png", dialog = "9900938"} --称号
		self.tagsPic[AvatarType_InnerCastle] = {icon = "dresstype_innerCastle.png", dialog = "9900944"} --9900944=内城装扮
		-- self.tagsPic[AvatarType_InnerCommon] = {icon = "dresstype_innerCastle.png", dialog = "9900944"} --9900944=内城装扮
		self.tagsPic[AvatarType_SkyCity_Skin] = {icon = "tiankongzhijing_jiayuan_01.png", dialog = "52802739"}
	end

	if AvatarController:getInstance():has_AvatarType_ForthTag() then
		self.tagsPic[AvatarType_ForthTag]={icon = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(avtar_ctrl:avatarTypeToCurrId(AvatarType_ForthTag)), "icon")..".png", dialog = ""}
	end
	-- dump(self.m_storeTags,"self.m_storeTags+++")
	-- dump(self.m_wardrobeTags,"self.m_wardrobeTags+++")
	idx = idx+1
    if idx > self:numberOfCellsInTableView(view) then
		return nil
    end
    local atype = 100

    if self.page == PAGE_STORE then
    	atype = self.m_storeTags[idx]
    else
    	atype = self.m_wardrobeTags[idx]
	end

	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		return AvatarTagCell.new(atype, self)
	else
		local cell = view:dequeueCell()
		if cell ~= nil then 
			cell:setData(atype)
		else
			cell = AvatarTagCell.new(atype, self)
		end
		return cell
	end
end

--tab
function AvatarViewEx:numberOfCellsInTableView(view)
	local size = 0
	if self.page == PAGE_STORE then
		size = #self.m_storeTags
	else
		size = #self.m_wardrobeTags
	end
	return size
end

function AvatarViewEx:onClickGotoScale()
	if SkinScaleMgrIns:isOpen() then
		local isOpenSucess = SkinScaleMgrIns:OpenView()
		if isOpenSucess then
			PopupViewController:call("removePopupView", self)
		end
	end
end

function AvatarViewEx:onSkinRebornDataBack(data)
	local returnNum = atoi(data.returnNum)
	FuMoNewMgr.getInstance():showRebornItemView(returnNum)
	FuMoNewMgr.getInstance():getFuMoNewCommod():reqSkinEffectNew()
end

function AvatarViewEx:onClickGotoFumo()
	FuMoNewMgr.getInstance():showView()
end

------------------------------------- 搜索功能 ------------------------------

function AvatarViewEx:showSearchNode()
	self.ui.m_searchNode:setScale(1)
    
    local listSize = self.ui.m_listNode:getContentSize()
    self.m_gridView:setViewSize(cc.size(listSize.width, listSize.height - s_search_height))
    self.m_gridView:updateInset()
    
    self.s_show_search_now = true
	if self.m_editBox == nil then
		self:createEditBox()
	end
end

function AvatarViewEx:hideSearchNode()
	local scale = cc.ScaleTo:create(0.05, 0.0)
    self.ui.m_searchNode:stopAllActions()
    self.ui.m_searchNode:runAction(scale)
       
    local listSize = self.ui.m_listNode:getContentSize()
    self.m_gridView:setViewSize(listSize)
    self.m_gridView:updateInset()
    self.m_gridView:getContainer():setPosition(self.m_gridView:minContainerOffset())
    
    self.s_show_search_now = false
	if self.m_editBox ~= nil then
		-- self.m_editBox:unregisterScriptEditBoxHandler()
		self.m_editBox:removeFromParent()
		self.m_editBox = nil
	end
end

function AvatarViewEx:scrollViewDidScroll(view)
	if not self.m_searchFunOn then
        return
    end
    local minOffset = view:minContainerOffset()
    local offset = view:getContentOffset()
    local sub = minOffset.y - offset.y
    sub = (sub > 0 and {sub} or {0})[1]
    local scale = sub / s_search_height
   
    if sub > 0 and view:isDragging() then
        self.s_show_search_will = true
        
        if not self.s_show_search_now then
            local scale = sub / s_search_height
            scale = scale < 1 and scale or 1
            self.ui.m_searchNode:setScale(scale)
		end
    end
    
    if self.s_show_search_will and not view:isDragging() and sub >= s_search_height then
        self:showSearchNode()
        self.s_show_search_will = false
    elseif self.s_show_search_will and not view:isDragging() and sub < s_search_height then
        self.s_show_search_now = false
        self.ui.m_searchNode:setScale(scale)
        if sub < 6 then
            self:hideSearchNode()
            self.s_show_search_will = false
		end
    end
end

function AvatarViewEx:onClickSearch()
	self.s_search_clicked = true
	if self.m_editBox:getText() == "" or self.m_searchName == self.m_editBox:getText() then
		return
	end
	self.m_searchName = self.m_editBox:getText()
	self.touchIndex = nil
    self:setSearchList()
	if #self.m_searchList <= 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9901103"))
	else 
		SearchStoreclick = true
	end

    self.m_gridView:reloadData()
end

--装扮商城搜索按钮触发事件
function AvatarViewEx:onClickSearchStore()

	if self.m_editBox:getText() == "" or self.m_searchName == self.m_editBox:getText() then
		return
	end
	self.m_searchName = self.m_editBox:getText()
	self.touchIndex = nil
    self:setSearchList()
	if #self.m_searchList <= 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9901103"))
	else
		SearchStoreclick = true
	end
    self.m_gridView:reloadData()
	--SearchStoreclick = false
end

function AvatarViewEx:getSearchStoreclick()
	return SearchStoreclick
end

function AvatarViewEx:onClickClear()
	local reset = true
	if self.m_searchName == "" then
		reset = false
	end

	if SearchStoreclick == true then
		SearchStoreclick = false
	end
	
	self.m_searchName = ""
	self.m_editBox:setText("")
	self.m_searchList = nil
	if reset then
		self.touchIndex = nil
		self.m_gridView:reloadData()
	end
end

function AvatarViewEx:clearSearchList()
	self.m_searchName = ""
	self.m_searchList = nil
end

function AvatarViewEx:createEditBox()
	if self.m_editBox then
        return
    end
	
	local editSize = self.ui.m_editNode:getContentSize()
	editSize = cc.size(editSize.width, editSize.height*2/3)
	-- self.m_editBox = InputFieldMultiLine:call("create", editSize, "", 18)
	-- self.m_editBox:call("setOnlySingleLine", true)
	-- self.m_editBox:call("setLineNumber", 1)
	-- self.m_editBox:call("setAddH", 5)
	-- self.m_editBox:call("setMoveFlag", true)
    -- self.m_editBox:call("setcalCharLen", true)
	-- self.m_editBox:call("setPlaceHolder", getLang("690071"))
	-- self.m_editBox:call("setMaxChars", 68)
	-- self.m_editBox:call("setFontColor", cc.c3b(255, 255, 255))
	-- tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 10))
	-- self.ui.m_editNode:addChild(self.m_editBox)

	local img = CCLoadSprite:call("createScale9Sprite", "BG_tongyongtouming.png")  
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(editSize, img)  --输入框尺寸，背景图片
	self.m_editBox:setAnchorPoint(cc.p(0,0))
	self.m_editBox:setPositionY(editSize.height/5)
	-- self.m_editBox:setPlaceholderFontSize(10)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY) 
	self.m_editBox:setPlaceHolder( getLang("690071") )
	-- self.m_editBox:setPlaceholderFontColor(cc.c3b(255,255,255))
	self.ui.m_editNode:addChild(self.m_editBox)
	-- local function editCB (strEventName,pSender)
	-- 	if tostring(pSender) == "began" then
	-- 		self.m_editBox:setText("")
	-- 	end
    -- end
    -- self.m_editBox:registerScriptEditBoxHandler(editCB)
end

function AvatarViewEx:setSearchList()
	local data = self:getCurShowData()
	local list = {}
	local name = ""
	for i=1, #data do
		local temp = data[i]
		a = type(temp)
		if type(temp) == "number" then
			name = getLang(CCCommonUtilsForLua:getPropById(tostring(temp), "name"))
		else
			name = getLang(CCCommonUtilsForLua:getPropById(tostring(temp.itemId), "name"))
		end
		if string.match(name, self.m_searchName) then
			table.insert(list, temp)
		end	
		-- if string.match(name, self.m_searchName) then
		-- 	table.insert(list, temp)
		-- end
	end
	self.m_searchList = list
end

function AvatarViewEx:getDataList()
	local data = self:getCurShowData()
	if self.m_searchList then
		data = self.m_searchList
	end
	return data
end
function AvatarViewEx:getId()
	-- self.itemidToId = self.ctl:
	-- if  self.itemidToId then
	-- 	return self.dataConfig
	-- else
	-- 	self.ctl:
end
return AvatarViewEx
