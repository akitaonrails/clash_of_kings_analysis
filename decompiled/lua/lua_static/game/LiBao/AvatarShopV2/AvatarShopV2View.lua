--新版装扮商城
local superClass = Drequire("game.avatar.AvatarViewEx")
local AvatarShopV2View = class('AvatarShopV2View',superClass)

local AvaShopV2Cell = Drequire("game.LiBao.AvatarShopV2.AvaShopV2Cell")
local AvaShopV2TagCell = Drequire("game.LiBao.AvatarShopV2.AvaShopV2TagCell")

local PAGE_STORE = 0
local PAGE_WARDROBE = 1

function AvatarShopV2View.create(activeStoreTag)
    CCLoadSprite:call("loadDynamicResourceByName", "dress_intr_face")
    
	local view = AvatarShopV2View.new()
	view.m_avatarSubObj = true
	Drequire("game.LiBao.AvatarShopV2.AvatarShopV2View_ui"):create(view, 1)
    if view:initSelf(activeStoreTag) then

    	view:postInit()
        return view
    end
    return nil
end

function AvatarShopV2View:postInit(  )
    self.m_storeSort = {}
	self:hideOldUI()

    --崔家豪，临时查看动画
    -- local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    -- local ani = IFSkeletonAnimation:call("create", rootPath.."skinparticle/face_Arab_Waterfall_03.json",rootPath.."sk_face_Arab_Waterfall.atlas")
    --     if ani then 
    --         ani:setToSetupPose()
    --         ani:setAnimation(0, aniname, isloop) --初始状态都是待机
    --         ani:setPosition(cc.p(200,200))
    --         self:addChild(ani)
    --     end
end

function AvatarShopV2View:hideOldUI(  )
	cclog("do hideOldUI,,,,")
    local t = {
        
        self.ui.m_nodeTab,
        self.ui.m_sceneNode,
        self.ui.m_roomNode,
        self.ui.m_nodeDressIntr,
        self.ui.m_nodeFetters,        
        self.ui.m_nodeSkinScale,

        self.ui.m_crystalSprite,
        self.ui.m_crystalLabel,
        self.ui.m_goldSprite,
        self.ui.m_goldLabel,
        self.ui.m_pieceSprite,
        self.ui.m_pieceLabel,
        self.ui.m_nodeGold,
        self.ui.m_titleBg,
        self.ui.m_descNode,
        -- self.ui.m_btnInfo,--道具说明按钮
        -- self.ui.m_titleTxt,
    }

    for _,v in ipairs(t) do
        v:setVisible(false)
    end

    self.ui.m_topNode:setPositionY( self.ui.m_topNode:getPositionY(  ) - 1 )
    --预览展示区域
    self:changeASCENE()
end

function AvatarShopV2View:setDynTitle( txt )
end

function AvatarShopV2View:onEnter()
    self.super.onEnter(self)
    ------------------更新钻石----------------------
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_REFRESH_CRYSTAL")
    local function refreshCrystal( ref )
		Dprint("refreshCrystal")
		self.ui.m_goldNum:setString(CC_CMDITOA(PlayerInfoController:getCrystalGold()))
	end
	local handler3 = self:registerHandler(refreshCrystal)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "MSG_REFRESH_CRYSTAL")
    ---------------------更新神秘碎片和闪耀宝石----------------------------------------------------------
    CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.tool.change")
    local function refreshGold( ref )
		-- if CCCommonUtilsForLua:isFunOpenByKey("mysterypiece_page") then
		-- 	-- self.ui.m_pieceLabel:setString(CC_CMDITOA(ToolController:getToolCount(AvatarController:getInstance():getItemDefaultCurrId())))
        --     self.ui.m_goldNum:setString(CC_CMDITOA(ToolController:getToolCount(AvatarController:getInstance():getItemDefaultCurrId())))
		-- end

		-- if AvatarController:getInstance():has_AvatarType_ForthTag() then
		-- 	local currId = tonumber(AvatarController:getInstance():avatarTypeToCurrId(AvatarType_ForthTag))
		-- 	-- self.m_topForthNode.m_innerTxt:setString(CC_CMDITOA(ToolController:getToolCount(currId)))
        --     self.ui.m_goldNum:setString(CC_CMDITOA(ToolController:getToolCount(currId)))
		-- end
		-- Dprint("refreshGold")
		-- if self.ui.m_goldLabel then
		-- 	self.ui.m_goldLabel:setString(CC_CMDITOA(GlobalData:call("getPlayerInfo"):getProperty("gold")))
		-- end
        if self.m_activeStoreTag == AvatarType_MysteryPiece or self.m_activeStoreTag == AvatarType_ForthTag or self.m_activeStoreTag == AvatarType_BrilliantPearl then
            self.ui.m_goldNum:setString(CC_CMDITOA(ToolController:getToolCount(AvatarController:getInstance():avatarTypeToCurrId(self.m_activeStoreTag))))
        end
		self:reloadView(self.touchIndex)
	end
	local handler4 = self:registerHandler(refreshGold)
    CCSafeNotificationCenter:registerScriptObserver(self, handler4, "msg.tool.change")
end

function AvatarShopV2View:initSelf( activeStoreTag )
    local re = self.super.initSelf(self,activeStoreTag)--调用父类方法
    local contentSize = self.ui.m_mainNode:getContentSize()
    
    -- self.ui.m_titleLabel:setString(getLang("9900289"))
    self.ui.m_titleTxt:setString(getLang("9900289"))
    self.ui.m_tagNode:setPositionX(0)
    self.ui.m_btnIndex:setPositionX(contentSize.width-self.ui.m_btnIndex:getContentSize().width/2-4)
    return re
end

function AvatarShopV2View:handleStoreTop(  )
    self.super.handleStoreTop(self)--调用父类方法
    --隐藏top栏闪耀宝石
    if self.m_topForthNode then
        self.m_topForthNode:setVisible(false)
    end
end

------------商店排序---------------
function AvatarShopV2View:SortStore()	
	local itemId = self:getCurrenItemId()	
	if self.m_storeSort and self.m_storeSort[itemId] == nil and itemId then
		self.m_storeSort[itemId]=true
		--self:sortStoreDataByTag(itemId)	

    end
end

function AvatarShopV2View:refresIcon(atype, frame)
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
	--self.ui.m_goldLabel:setVisible(atype ~= 99)
end

function AvatarShopV2View:sortStoreDataByTag(tag)	

	local function sort(a, b)
		local _tag_a =AvatarController:getInstance():isAlreadyHave(a)
		local _tag_b =AvatarController:getInstance():isAlreadyHave(b)
		if not _tag_a and _tag_b then
			return true
		end
		return false
	end
	if self.m_storeData[tag] then
		table.sort(self.m_storeData[tag], sort)
	end
end
--点击页签刷新
function AvatarShopV2View:refreshView(  )
	self:SortStore()
	self.super.refreshView(self)
    self:refreshIcon()
end
------------商店排序---------------

function AvatarShopV2View:refreshIcon()
    self.ui.m_nodeGold:setVisible(true)
    if self.m_activeStoreTag == AvatarType_Diamond then

        --钻石
        self.ui.m_goldIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "diamond.png"))
        self.ui.m_goldNum:setString("0")
        if PlayerInfoController:getCrystalGold() then
            self.ui.m_goldNum:setString(CC_CMDITOA(PlayerInfoController:getCrystalGold()))
        end

    elseif self.m_activeStoreTag == AvatarType_MysteryPiece then
         
        --神秘碎片
        local default_currId = AvatarController:getInstance():getItemDefaultCurrId()
        self.ui.m_goldIcon:setSpriteFrame(CCLoadSprite:call("loadResource", CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(default_currId), "icon")..".png"))
        self.ui.m_goldNum:setString("0")   
        self.ui.m_goldNum:setString(CC_CMDITOA(ToolController:call("getToolInfoForLua", default_currId):call("getCNT")))

    elseif self.m_activeStoreTag == AvatarType_ForthTag or self.m_activeStoreTag == AvatarType_BrilliantPearl then

        --闪耀宝石
        local aMgrIns = AvatarController:getInstance()
        -- local forth_type = aMgrIns:findNot_Coin_Diamon_Mestery(self.m_storeTags)
        local forth_type = self.m_activeStoreTag
        if forth_type then
            local itemId = aMgrIns:avatarTypeToCurrId(forth_type)
            self.ui.m_goldIcon:setSpriteFrame(CCLoadSprite:call("loadResource", CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(itemId), "icon")..".png"))
            local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
            self.ui.m_goldNum:setString(tostring(tinfo and tinfo:call("getCNT") or '0'))
        end
        
    end
end

--点商品
function AvatarShopV2View:onCellTouched( index )
    self.super.onCellTouched(self , index)
    local itemId
    local data
    local isClick = self:getSearchStoreclick()  --是否处于搜索状态
    if isClick == true then  
        data = self:getDataList()
        itemId = data[index]   --处于搜索状态时，从搜索列表里寻找物体id
    else
        itemId = self.m_storeData[self.m_activeStoreTag][index]
    end

   
    local skin = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "skin")
    local toolName
    local baseBuff = AvatarBuffController:getBufListById(itemId)
	if skin then
		toolName = getLang(skin)
	end

    local toolDes = getLang(CCCommonUtilsForLua:getPropById(tostring(itemId), "description"))

    if itemId < AvatarType_MAX then
        -- 101474=经典
        -- 101475=开启后，主城场景中和世界场景中的城堡外形改变为经典外形
        toolName = getLang("101474")
        toolDes = getLang("101475")
    end
    
    if toolName ~= nil and toolName ~= "" then
        self.ui.m_btnInfo:setVisible(true)
        self.ui.m_titleBg:setVisible(true)
        self.ui.m_titleLabel:setString(toolName)
    else
        self.ui.m_titleBg:setVisible(false)
    end

    if toolDes ~= nil and toolDes ~= "" then
        self.ui.m_btnInfo:setVisible(true)
    end

    --加属性
    local content = ""
    if #baseBuff > 0 then
        self.ui.m_descNode:setVisible(true)
        for k,v in pairs(baseBuff or {}) do
			content = content .. getLang(v.dialogId,tostring(v.effValue)) .. " "
		end
        self.ui.m_desLabel:setString(content)
    else
        self.ui.m_descNode:setVisible(false)
    end
end

function AvatarShopV2View:tableCellAtIndexMain( view, idx )
	if not idx then 
		return 
	end

	local idx1 = 3*idx + 1
	local idx2 = idx1 + 1
	local idx3 = idx2 + 1
	local data = self:getCurShowData()
    
    local isStoreClick = self:getSearchStoreclick()  --判断装扮商城是否处于搜索状态下
    if isStoreClick == true then
        data = self:getDataList()
    end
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
		cell = AvaShopV2Cell.new(idx1,idx2,idx3, self, self.ui.m_listNode)
	end
	cell:showBottomNode(bigCell)
	return cell
end

function AvatarShopV2View:cellSizeForTableMain(view, idx)
    return 198 , 250
end

-- 获取商店数据
function AvatarShopV2View:generateStoreData(  )
    self.super.generateStoreData(self)
    --去掉金币
    -- table.remove(self.m_storeTags,table.rFindVar(self.m_storeTags,AvatarType_Coin))
    --重新定义页签
    self.m_storeTags = {AvatarType_BrilliantPearl,AvatarType_MysteryPiece,AvatarType_ForthTag}
    self.m_activeStoreTag=AvatarType_BrilliantPearl
end

-- 点击信息
function AvatarShopV2View:onClickBtnInfo( )
    
    local currTypeMap = {
        [AvatarType_ForthTag] = {350370,9900965},
        [AvatarType_MysteryPiece] = {350148,9900964},
        [AvatarType_BrilliantPearl] = {9900956,9900963},
    }
    -- local itemId = self.m_storeData[self.m_activeStoreTag][self.touchIndex]
    -- local skin = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "skin")
    -- local toolName
    -- local baseBuff = AvatarBuffController:getBufListById(itemId)
	-- if skin then
	-- 	toolName = getLang(skin)        
	-- end
    -- local toolDes = getLang(CCCommonUtilsForLua:getPropById(tostring(itemId), "description"))
    -- if itemId < 200 then
    --     -- 101474=经典
    --     -- 101475=开启后，主城场景中和世界场景中的城堡外形改变为经典外形
    --     toolName = getLang("101474")
    --     toolDes = getLang("101475")
    -- end

    local params = {}
    params.title = getLang(currTypeMap[self.m_activeStoreTag][1])
    params.info = getLang(currTypeMap[self.m_activeStoreTag][2])
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

--覆盖AvatarViewEx的tableCellAtIndex
function AvatarShopV2View:tableCellAtIndex(view, idx)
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
        self.tagsPic[AvatarType_BrilliantPearl]={icon = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(avtar_ctrl:avatarTypeToCurrId(AvatarType_BrilliantPearl)), "icon")..".png",dialog = ""}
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
		return AvaShopV2TagCell.new(atype, self)
	else
		local cell = view:dequeueCell()
		if cell ~= nil then 
			cell:setData(atype)
		else
			cell = AvaShopV2TagCell.new(atype, self)
		end
		return cell
	end
end

return AvatarShopV2View