--兑换商城的cell
local AvatarCell = class("AvatarCell", function (  )
	return cc.TableViewCell:create()
end)

require("game.avatar.AvatarController")
local FuMoBuffInfoCell = Drequire('game.FuMo.FuMoBuffInfoCell')
local SkinScaleMgrIns = require('game.skinScale.SkinScaleMgr').getInstance()
local cell_index_1 = 1
local cell_index_2 = 2
local cell_index_3 = 3

local PAGE_STORE = 0
local PAGE_WARDROBE = 1

isNew1 = false  --是否是新的
isNew2 = false
isNew3 = false

function AvatarCell:ctor( idx1,idx2,idx3, father, boundNode )
	self.dataIndex1 = idx1
	self.dataIndex2 = idx2
	self.dataIndex3 = idx3
	self.father = father
	self.boundNode = boundNode
	self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "AvatarCellNewEx.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end
    self:addChild(node)

    self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

    self:setData(idx1,idx2,idx3)
end

--购买皮肤
function AvatarCell:onBuyButton1Click(  )
	dump(self.father.touchIndex,"AvatarCell:onBuyButton1Click+++")
	if not self:isStore() then
		dump("error, not store+++1261")
		return
	end
	if not self.father.touchIndex then
		dump("error, no self.father.touchIndex+++1265")
		return 
	end
	local itemId = self:getItemId(self.father.touchIndex)
	if not itemId then 
		dump("error, no itemId+++1271")
		return 
	end

	local sellItemInfo = AvatarController:getInstance().avatarShopConfig[itemId]
	if nil == sellItemInfo then
		dump("error, no sellitemid+++1276")
		return
	end
	self.sellitemid = sellItemInfo.id
	local value1 = tonumber(sellItemInfo.value1)--sellItemInfo:getProperty("m_value1")
	if tonumber(sellItemInfo.value1_type) == 8 then
		if value1 > PlayerInfoController:getCrystalGold() then
			local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
			PopupViewController:call("addPopupView", view)
			return
		end
	elseif tonumber(sellItemInfo.value1_type) == 11 then
		local currId = tonumber(AvatarController:getInstance():getItemCurrId(sellItemInfo))
		local be_defalut_currId = currId == AvatarController:getInstance():getItemDefaultCurrId()
		if ToolController:call("getToolInfoForLua", currId) ~= nil then
			if value1 > ToolController:call("getToolInfoForLua", currId):call("getCNT") then
				LuaController:flyHint("", "", getLang(be_defalut_currId and "350150" or "9711429"))	--350150=神秘碎片不足
				return
			end
		end
	else
		if value1 > GlobalData:call("getPlayerInfo"):getProperty("gold") then
			YesNoDialog:call("gotoPayTips")
			return
		end
	end
	
	local ainfo = AvatarController:call("getAvatarInfoByGoodsId", itemId)
	if self:isStore() and ainfo == nil then
		ainfo = AvatarController:getInstance():getAiInfo(itemId)
	end
	if AvatarType_Item == ainfo:call('getAvatarType') then
		AvatarController:getInstance():buyItem(itemId, 'AvatarView.confirmBuyItem')
		return
	end

	local function fun(  )
		--【Awen】使用新的购买协议
		if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
			AvatarController:getInstance():reqBuyItem(self.sellitemid, 1)
		else
			ToolController:call("shopBuyTool", self.sellitemid, 1, value1)
		end
	end
	local dia = YesNoDialog:call("show", getLang("104919"), cc.CallFunc:create(fun))	--104919=我的领主，你确定购买此件物品吗？
	dia:call("showCancelButton")
	dia:call("setYesButtonTitle", getLang("confirm"))
	dia:call("setNoButtonTitle", getLang("cancel_btn_label"))
end

function AvatarCell:onFuMoBtnClick(  )
	dump("AvatarCell:onFuMoBtnClick+++")
    local tblParams = {mainViewId="FuMoView", goodsId=self.currentGoodsId}
    local JumpPageController = Drequire("game.JumpPageController")
	JumpPageController:jump2CommonPage( tblParams )	
end

function AvatarCell:onFuMoUseBtnClick(  )
	self:onUseButton1Click()
end

--使用皮肤
function AvatarCell:onUseButton1Click(  )
	local saveTime = atoi(cc.UserDefault:getInstance():getStringForKey("SKIN_SCALE_CHANGE_CONFIRM", ""))
	local curTime = getTimeStamp()
	if curTime < saveTime 
	or not SkinScaleMgrIns:checkIsAllMatchStatus()
	or not self:isCellNeedScaleComfirm() then
		self:onUseChoose()
	else
		local function callback()
			self:onUseChoose()
			SkinScaleMgrIns:clearSkinScales()
		end
		local params = {strTip = getLang("52092118"), 
		strCheckIsNotShowToday = "SKIN_SCALE_CHANGE_CONFIRM",
		onOkChkCallback = callback}
		local view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureConfirm"):create(params)
		PopupViewController:addPopupView(view)
	end 
end

function AvatarCell:isCellNeedScaleComfirm()
	if not self.father.touchIndex or not self.father.m_activeWardrobeTag then
		return false
	end
	if self.father.m_activeWardrobeTag == AvatarType_None then
		-- local _data = self.father.m_wardrobeData[self.father.m_activeWardrobeTag][self.father.touchIndex]
		local _data = self:getData(self.father.touchIndex)
		if not _data then 
			return false
		end
		local atype = _data.tag
		return SkinScaleMgrIns:checkIsSkinScaleType(atype)
	end
	return SkinScaleMgrIns:checkIsSkinScaleType(self.father.m_activeWardrobeTag)
end

function AvatarCell:onUseChoose(  )
	dump(self.father.touchIndex,"AvatarCell:onUseButton1Click+++")
	if not self.father.touchIndex or not self.father.m_activeWardrobeTag then
		dump(self.father.m_activeWardrobeTag, "error, no self.father.touchIndex+++1304")
		return 
	end
	-- local data = self.father.m_wardrobeData[self.father.m_activeWardrobeTag][self.father.touchIndex]
	local data = self:getData(self.father.touchIndex)
	if not data or not data.itemId then 
		dump(data,"error, no data+++1309",10)
		return 
	end
	if data.isInBag then
		local itemId = data.itemId
		local hasPerSkin,perData = AvatarController:getInstance():hasPermanentSkin(itemId)
		if hasPerSkin then
			local per_name = string.split(perData.name,'|')
			CCCommonUtilsForLua:call("flyHint", "", "", getLang('113207',getLang(per_name[1],getLang(per_name[2]),getLang(per_name[3]) )))
			return
		end
		ToolController:call("useTool", itemId, 1, true, false)
        self.m_useButton1:setEnabled(false)
        self.father.curUseItemId = itemId        
	else
		if data.endTime > 0 and data.endTime < GlobalData:call("getWorldTime") then
			return
		end
		if data.itemId <  AvatarType_MAX then
			AvatarController:call("startCancelAvatar", data.itemId)
			self.m_useButton1:setEnabled(false)
			local actStatus = AvatarController:call("getActiveStatusByType", self.father.m_activeWardrobeTag)
			if actStatus > 0 then 
				DressIntroductionController:rmFuMoSkills(tostring(actStatus))
			end
		else
			local ainfo = AvatarController:call("getAvatarInfoByGoodsId", data.itemId)
			if ainfo then
				AvatarController:call("startActiveAvatar", ainfo:call("getStatusId"))
				self.m_useButton1:setEnabled(false)
			end
		end
	end
end

--购买礼盒
function AvatarCell:onBuyButton2Click(  )
	dump(self.father.touchIndex,"AvatarCell:onBuyButton2Click+++")
	if not self.father.touchIndex then
		dump("error, no self.father.touchIndex+++1337") 
		return
	end
	local ainfo = self:getAInfo(self.father.touchIndex)
	if not ainfo then 
		dump("error, no ainfo+++1338")
		return
	end
	local itemId = self:getItemId(self.father.touchIndex)
	if not itemId then 
		dump("error, no itemId+++1347")
		return
	end
	if AvatarType_Item == ainfo:call("getAvatarType") then --AvatarType_Item，奖励的盒子
		local dict = CCDictionary:create()
		local rewardStr = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "reward_info")

		-- @see open_GoodsRewardListView
		local rewardVec = string.split(rewardStr, '|')
		local rewardId = rewardVec[1]
		local rwd = GlobalData:call("getCachedRewardData", rewardId)
	    local rwdData = arrayToLuaTable(rwd)

	    if #rwdData == 0 then
		    GlobalData:call("checkAndRequestRewardData", rewardId)
	    end
	    local titleName
	    if #rewardVec < 2 then
		    titleName = getLang("9200246")
		else
			if tonumber(rewardVec[2]) == 0 then
				titleName = getLang("9200246")
	    	else
	    		titleName = getLang("9200247")
	    	end
	    end
	    local param = {rewardId = rewardId, reward = rwdData, btnName = getLang("101274"), titleName = titleName, rewardInfo = rewardVec}
		local view = Drequire("game.avatar.RewardListAvatarItemView"):create(itemId, param)
		PopupViewController:addPopupView(view)
	end
end

--使用盒子
function AvatarCell:onUseButton2Click(  )
	dump(self.father.touchIndex,"AvatarCell:onUseButton2Click+++")
	if not self.father.touchIndex then 
		dump("error:not self.father.touchIndex+++1377")
		return
	end
	local itemId = self:getItemId(self.father.touchIndex)
	if not itemId then 
		dump("error:no itemId+++1382")
		return 
	end
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("ToolNumSelectView"), "name")
    dict:setObject(CCString:create(tostring(itemId)), "itemId")
    dict:setObject(CCString:create(tostring(0)), "opFrom")
    dict:setObject(CCString:create(""), "targetId")
    LuaController:call("openPopViewInLua", dict)
end

--查看盒子信息
function AvatarCell:onCheckButtonClick(  )
	dump(self.father.touchIndex,"AvatarCell:onCheckButtonClick+++")
	if not self.father.touchIndex then
		dump(self.father.touchIndex, "error, no self.father.touchIndex+++1397") 
		return
	end
	local ainfo = self:getAInfo(self.father.touchIndex)
	if not ainfo then 
		dump("error:not ainfo+++1403")
		return
	end
	local itemId = self:getItemId(self.father.touchIndex)
	if not itemId then 
		dump("error:not itemId+++1408")
		return
	end
	if AvatarType_Item == ainfo:call("getAvatarType") then --AvatarType_Item，奖励的盒子
		local dict = CCDictionary:create()
		local rewardStr = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "reward_info")

		-- @see open_GoodsRewardListView
		local rewardVec = string.split(rewardStr, '|')
		local rewardId = rewardVec[1]
		local rwd = GlobalData:call("getCachedRewardData", rewardId)
	    local rwdData = arrayToLuaTable(rwd)

	    if #rwdData == 0 then
		    GlobalData:call("checkAndRequestRewardData", rewardId)
	    end
	    local titleName
	    if #rewardVec < 2 then
		    titleName = getLang("9200246")
		else
			if tonumber(rewardVec[2]) == 0 then
				titleName = getLang("9200246")
	    	else
	    		titleName = getLang("9200247")
	    	end
	    end
	    local param = {rewardId = rewardId, reward = rwdData, btnName = getLang("101274"), titleName = titleName, rewardInfo = rewardVec}
		local view = Drequire("game.avatar.RewardListAvatarItemView"):create(itemId, param)
		PopupViewController:addPopupView(view)
	end
end

-- 点击偏好
function AvatarCell:onClickBtnLike()
	local _ainfo = AvatarController:call("getAvatarInfoByGoodsId", self:getItemId(self.father.touchIndex))
	if _ainfo then
		-- local _data = self.father.m_wardrobeData[self.father.m_activeWardrobeTag][self.father.touchIndex]
		local _data = self:getData(self.father.touchIndex)
		if (not _data) or not _data.itemId then 
			return 
		end
		self.father.SetLikeButtonClick()
		AvatarController:getInstance():reqLike(_ainfo:call("getStatusId"), _data.mark == 0)
	end
end

function AvatarCell:getAvatarType(  ) --当前是哪个tab
	if self:isStore() then
		return self.father.m_activeStoreTag
	end
	return self.father.m_activeWardrobeTag
end

function AvatarCell:getAInfo( dataIndex )
	local itemId = self:getItemId(dataIndex)
	Dprint("AvatarCell:getAInfo ", itemId)
	local ainfo = AvatarController:call("getAvatarInfoByGoodsId", itemId)
	if self:isStore() and ainfo == nil then
		ainfo = AvatarController:getInstance():getAiInfo(itemId)
	end 
	return ainfo
end

function AvatarCell:getItemId( dataIndex )
	-- if self:isStore() then
	-- 	return self.father.m_storeData[self.father.m_activeStoreTag][dataIndex]
	-- else
	-- 	-- dump(self.father.m_wardrobeData[self.father.m_activeWardrobeTag] ,"AvatarCell:getItemId")
	-- 	return self.father.m_wardrobeData[self.father.m_activeWardrobeTag][dataIndex].itemId
	-- end

	if self:isStore() then
		return self.father:getDataList()[dataIndex]
	else
		return self.father:getDataList()[dataIndex].itemId
	end
end

function AvatarCell:getData( dataIndex )
	-- if self:isStore() then
	-- 	return self.father.m_storeData[self.father.m_activeStoreTag][dataIndex]
	-- else
	-- 	return self.father.m_wardrobeData[self.father.m_activeWardrobeTag][dataIndex]
	-- end
	return self.father:getDataList()[dataIndex]
end

function AvatarCell:addYongJiuStars( cellIndex )
	local parent,yongJiuAniRootNode = self:getYongJiuRootNode(cellIndex)
	if yongJiuAniRootNode then 
		local path = self.rootPath.."wardrobe_yongjiu_star"
		local particle = ParticleController:call("createParticleForLua", path)
		if particle then
			particle:setPositionY(45)
			particle:setScale(1.2)
			yongJiuAniRootNode:addChild(particle)
		end
	end 
end

function AvatarCell:addYongJiuSplash(cellIndex)
	local parent,yongJiuAniRootNode = self:getYongJiuRootNode(cellIndex)
	if yongJiuAniRootNode then 
	    local skin_file = self.rootPath.."sk_wardrobe_spine.atlas"
	    local skin_json = self.rootPath.."wardrobe_spine.json"
	    if cc.FileUtils:getInstance():isFileExist(skin_file) and cc.FileUtils:getInstance():isFileExist(skin_json) then
	        local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
	        if animationObj then
	            animationObj:setAnimation(0, "animation", true)
	            yongJiuAniRootNode:addChild(animationObj)
	        end
	    end
	end
end

function AvatarCell:createYongJiuLable( )
	local yongJiuLabel = cc.Label:create()
	yongJiuLabel:setAnchorPoint(cc.p(0.5, 0))
 	yongJiuLabel:setSystemFontSize(18)
 	yongJiuLabel:setColor(cc.c3b(255, 233, 108))
 	yongJiuLabel:setString(getLang("101502")) --‘永久’
 	yongJiuLabel:setPositionY(8)
 	return yongJiuLabel
end

function  AvatarCell:addYongJiuLable( cellIndex )
	local parent,yongJiuAniRootNode = self:getYongJiuRootNode(cellIndex)
	if yongJiuAniRootNode then 
		local yongJiuLabel = self:createYongJiuLable()
	 	yongJiuAniRootNode:addChild(yongJiuLabel)
	end
end

function AvatarCell:getYongJiuRootNode( cellIndex )
	local function createRootNode( parent )
		local yongJiuAniRootNode = cc.Node:create()
		yongJiuAniRootNode:setPositionX(self.m_selectedSpr1:getContentSize().width/2)
		parent:addChild(yongJiuAniRootNode)
		return yongJiuAniRootNode
	end
	local parent = nil
	local yongJiuAniRootNode = nil
	if cellIndex == cell_index_1 then
		parent = self.m_Node1
		if not self.m_yongJiuAniRootNode1 then 
			self.m_yongJiuAniRootNode1 = createRootNode(parent)
		end
		yongJiuAniRootNode = self.m_yongJiuAniRootNode1
	elseif cellIndex == cell_index_2 then
		parent = self.m_Node2
		if not self.m_yongJiuAniRootNode2 then 
			self.m_yongJiuAniRootNode2 = createRootNode(parent)
		end
		yongJiuAniRootNode = self.m_yongJiuAniRootNode2
	elseif cellIndex == cell_index_3 then
		parent = self.m_Node3
		if not self.m_yongJiuAniRootNode3 then 
			self.m_yongJiuAniRootNode3 = createRootNode(parent)
		end
		yongJiuAniRootNode = self.m_yongJiuAniRootNode3
	else
		dump("error1386+++")
	end
	return parent,yongJiuAniRootNode
end

--添加永久动画到AvatarCell
function  AvatarCell:addYongJiuAnimation( cellIndex )
	-- dump(cellIndex, "AvatarCell:addYongJiuAnimation+++")
	local rootNode = nil
	if cellIndex == cell_index_1 then
		rootNode = self.m_yongJiuAniRootNode1
	elseif cellIndex == cell_index_2 then
		rootNode = self.m_yongJiuAniRootNode2
	elseif cellIndex == cell_index_3 then
		rootNode = self.m_yongJiuAniRootNode3
	else
		dump("error, wrong cellIndex1412+++")
		return
	end
	if rootNode then 
		-- dump("tip, already added+++")
		return
	end
	local parent,yongJiuAniRootNode = self:getYongJiuRootNode(cellIndex)
	if not yongJiuAniRootNode then 
		dump("error, fail yongJiuAniRootNode 1525+++")
		return 
	end

	self:addYongJiuSplash(cellIndex)
	self:addYongJiuLable(cellIndex)
	self:addYongJiuStars(cellIndex)
end

function  AvatarCell:setYongJiuAniVisible(visible,cellIndex)
	local yongJiuAniRootNode = nil
	if cellIndex == cell_index_1 then
		yongJiuAniRootNode = self.m_yongJiuAniRootNode1
	elseif cellIndex == cell_index_2 then
		yongJiuAniRootNode = self.m_yongJiuAniRootNode2
	elseif cellIndex == cell_index_3 then
		yongJiuAniRootNode = self.m_yongJiuAniRootNode3
	else
		dump(cellIndex,"tip 1412+++")
		return
	end
	if yongJiuAniRootNode then 
		yongJiuAniRootNode:setVisible(visible)
	end
end

function AvatarCell:setData( idx1,idx2,idx3 )
	self.dataIndex1 = idx1
	self.dataIndex2 = idx2
	self.dataIndex3 = idx3
	isNew1 = false
	isNew2 = false
	isNew3 = false
	self:setCellData(cell_index_1, idx1)
	self:setCellData(cell_index_2, idx2)
	self:setCellData(cell_index_3, idx3)
end

function AvatarCell:getIsNew()
	local isNew ={isNew1,isNew2,isNew3}
	return isNew
end

function AvatarCell:setCellData( cellIndex, dataIndex )
	local haveNode = nil
	local bottomNode = nil
	local leftLabel = nil
	local goldNode = nil
	local redFlag = nil
	local haveLabel = nil
	local goldLabel = nil
	local goldSprite = nil
	local mSprite = nil
	local headNode = nil
	local fumoNode = nil
	local fumoLvLable = nil
	local _nodeOn = nil
	local _flagCollect = nil
	if cellIndex == cell_index_1 then
		if dataIndex then 
			haveNode = self.m_haveNode1
			bottomNode = self.m_bottomNode1
			leftLabel  = self.m_leftLabel1
			goldNode = self.m_goldNode1
			redFlag = self.m_redFlag1
			haveLabel = self.m_haveLabel1
			goldLabel = self.m_goldLabel1
			goldSprite = self.m_goldSprite1
			mSprite = self.m_sprite1
			selectedSpr = self.m_selectedSpr1
			headNode = self.m_headNode1
			fumoNode = self.m_nodeFumo1
			fumoLvLable = self.m_labelFumo1
			_nodeOn = self.m_nodeOn1
			_flagCollect = self.m_flagCollect1
			self.m_Node1:setVisible(true)
		else
			self.m_nodeFumo1:setVisible(false)
			self.m_Node1:setVisible(false)
			self.m_selectNode1:setVisible(false)
			return
		end
	elseif cellIndex == cell_index_2 then 
		if dataIndex then 
			haveNode = self.m_haveNode2
			bottomNode = self.m_bottomNode2
			leftLabel  = self.m_leftLabel2
			goldNode = self.m_goldNode2
			redFlag = self.m_redFlag2
			haveLabel = self.m_haveLabel2
			goldLabel = self.m_goldLabel2
			goldSprite = self.m_goldSprite2
			mSprite = self.m_sprite2
			selectedSpr = self.m_selectedSpr2
			headNode = self.m_headNode2
			fumoNode = self.m_nodeFumo2
			fumoLvLable = self.m_labelFumo2
			_nodeOn = self.m_nodeOn2
			_flagCollect = self.m_flagCollect2
			self.m_Node2:setVisible(true)
		else
			self.m_nodeFumo2:setVisible(false)
			self.m_Node2:setVisible(false)
			self.m_selectNode2:setVisible(false)
			return
		end
	elseif cellIndex == cell_index_3 then 
		if dataIndex then 
			haveNode = self.m_haveNode3
			bottomNode = self.m_bottomNode3
			leftLabel  = self.m_leftLabel3
			goldNode = self.m_goldNode3
			redFlag = self.m_redFlag3
			haveLabel = self.m_haveLabel3
			goldLabel = self.m_goldLabel3
			goldSprite = self.m_goldSprite3
			mSprite = self.m_sprite3
			selectedSpr = self.m_selectedSpr3
			headNode = self.m_headNode3
			fumoNode = self.m_nodeFumo3
			fumoLvLable = self.m_labelFumo3
			_nodeOn = self.m_nodeOn3
			_flagCollect = self.m_flagCollect3
			self.m_Node3:setVisible(true)
		else
			self.m_nodeFumo3:setVisible(false)
			self.m_Node3:setVisible(false)
			self.m_selectNode3:setVisible(false)
			return
		end
	else
		dump("error+++1448")
		return
	end

	fumoNode:setVisible(false)
	haveNode:setVisible(false)
	bottomNode:setVisible(false)
	leftLabel:setVisible(false)
	goldNode:setVisible(false)
	redFlag:setVisible(false)
	_flagCollect:setVisible(false)
	self:setYongJiuAniVisible(false,cellIndex)

	local ainfo = self:getAInfo(dataIndex)
	local now = GlobalData:call("getWorldTime")
	--local isReadyhaveBag

	if self:isStore() then
		self.m_nodeLike:setVisible(false)
		goldNode:setVisible(true)
	    haveLabel:setString(getLang("114126"))	-- 114126=已拥有
		--local itemId = tonumber(ainfo:call("getItemId"))
	    -- if ainfo and AvatarController:getInstance():isAlreadyHave(ainfo:call("getItemId")) then
		-- if ainfo and AvatarController:getInstance():getIsReady(itemId)then
	    -- 	Dprint("haveNode:setVisible(true)_11111")
		-- 	haveNode:setVisible(true)
		-- end
		-- if ainfo and AvatarController:getInstance():getIsNew(itemId)then
		-- 	if cellIndex == cell_index_1 then
		-- 		isNew1 = true
		-- 	elseif cellIndex == cell_index_2 then
		-- 		isNew2 = true
		-- 	elseif cellIndex == cell_index_3 then
		-- 		isNew3 = true
		-- 	end
		-- end

		-- 下方的显示
		if ainfo then
			local sellItemInfo = AvatarController:getInstance().avatarShopConfig[self:getItemId(dataIndex)]
			if sellItemInfo then --and sellItemInfo:call("isValidToSell")
				itemId = sellItemInfo.item_id
				item = sellItemInfo.item_id
				if  AvatarController:getInstance():getIsNew(itemId) and AvatarController:getInstance():isHave(itemId) ==false then
					if cellIndex == cell_index_1 then
						isNew1 = true
					elseif cellIndex == cell_index_2 then
						isNew2 = true
					elseif cellIndex == cell_index_3 then
						isNew3 = true
					end
				end

				if AvatarController:getInstance():getIsReady(itemId)then
					Dprint("haveNode:setVisible(true)_11111")
					haveNode:setVisible(true)
				end

				bottomNode:setVisible(true)
				goldLabel:setString(CC_CMDITOA(tonumber(sellItemInfo.value1)))
				-- Dprint("1212121212",sellitemid, sellItemInfo:getProperty("m_value1"),CCCommonUtilsForLua:getPropById(sellitemid, "value1_type"))
				if tonumber(sellItemInfo.value1_type) == 8 then -- 如果为钻石
					goldSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "diamond.png"))
					CCCommonUtilsForLua:call("setSpriteMaxSize", goldSprite, 36, true)
				elseif tonumber(sellItemInfo.value1_type) == 11 then -- 如果为神秘礼盒碎片
					local currId = AvatarController:getInstance():getItemCurrId(sellItemInfo)
					goldSprite:setSpriteFrame(CCLoadSprite:call("loadResource", CCCommonUtilsForLua:getPropByIdGroup("goods", currId, "icon")..".png"))
					CCCommonUtilsForLua:call("setSpriteMaxSize", goldSprite, 36, true)
				else
					goldSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "ui_gold.png"))
					CCCommonUtilsForLua:call("setSpriteMaxSize", goldSprite, 36, true)
				end
			end
		end
	else
		haveLabel:setString(getLang("169629"))	-- 169629=激活中
		leftLabel:setVisible(true)
		if ainfo then
			bottomNode:setVisible(true)
		end
		local actStatus = AvatarController:call("getActiveStatusByType", self.father.m_activeWardrobeTag)
		local tdata = self:getData(dataIndex)
		--【Awen】设置偏好
		if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
			self.m_nodeLike:setVisible(true)
			_flagCollect:setVisible(tdata.mark > 0)
		end
		if tdata.isInBag then
			local tinfo = ToolController:call("getToolInfoForLua", tdata.itemId)
			if tinfo then
				-- 105546=剩余
				leftLabel:setString(getLang("105546") .. CC_CMDITOA(tinfo:call("getCNT")))
				local isFirstShow = cc.UserDefault:getInstance():getBoolForKey("Avatar_atype_showed_" .. tostring(ainfo:call("getAvatarType")), false) == false
				Dprint("isFirstShow ", ainfo:call("getAvatarType"), isFirstShow)
				local tag = "Avatar_item_show_num_by_id_"
				tag = tag .. tostring(tdata.itemId)
				if isFirstShow == false then
					local lastShowNum = cc.UserDefault:getInstance():getIntegerForKey(tag, 0)
					local nowNum = tinfo:call("getCNT")
					if nowNum > lastShowNum then
						redFlag:setVisible(true)
					end
				end
			end
		else
			if ainfo then
				-- 101502=永久
				if tdata:isYongjiuStatus() then
					leftLabel:setString("")--不使用旧版‘永久’标签
					self:addYongJiuAnimation(cellIndex)
					self:setYongJiuAniVisible(true,cellIndex)
					
					local isSkinCanFuMo = FuMoController:isSkinCanFuMo(tostring(tdata.itemId))
					if isSkinCanFuMo and fumoLvLable then 
						fumoNode:setVisible(true)
    					local lv = FuMoController:getSkinLv(tostring(tdata.itemId)) 
						fumoLvLable:setString(getLang("102272", tostring(lv)))
					end
				else
					local left = tdata.endTime - now
					left = math.max(0, left)
					leftLabel:setString(format_time(left))
				end
				if ainfo:call("getStatusId") == actStatus then
					Dprint("haveNode:setVisible(true)_22222")
					haveNode:setVisible(true) --激活中
				end
			else
				leftLabel:setString(getLang("101474"))	-- 101474=经典
				if self.father.m_activeWardrobeTag == 0 then
					if self:getData(dataIndex).tag then
						actStatus = AvatarController:call("getActiveStatusByType", self:getData(dataIndex).tag)
					else
						actStatus = AvatarController:call("getActiveStatusByType", self:getItemId(dataIndex))
					end
				end
				if actStatus == 0 then
					Dprint("haveNode:setVisible(true)_33333")
					haveNode:setVisible(true)
				end
			end
		end
	end

	local iconStr = "avatar_zhanshi_" .. tostring(self:getItemId(dataIndex)) .. ".png"
	if ainfo then
		--读高清图标
		iconStr = "avatar_zhanshi_" .. ainfo:call("getName") .. ".png"
	end
	local _avatarFrame = CCLoadSprite:call("getSF", iconStr)
	if ainfo then
		if AvatarType_Item == ainfo:call("getAvatarType") then
			-- local sellitemid = ToolController:call("getAvatarSellMapIdByItemId", )
			Dprint('iconStr AvatarType_Item', sellitemid)
	        iconStr = CCCommonUtilsForLua:call("getIcon", tostring(self:getItemId(dataIndex)), CCLoadSpriteType.CCLoadSpriteType_GOODS)
	        mSprite:setVisible(true)
        elseif AvatarType_HeadFrame == ainfo:call("getAvatarType") then 
        	mSprite:setVisible(false)
        	local statusId = CCCommonUtilsForLua:getPropById(tostring(self:getItemId(dataIndex)), "para1")
        	local frameId = CCCommonUtilsForLua:getPropById(statusId, "frameID")
        	local pic = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("pic")
        	local picVer = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("picVer")
        	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")

        	local picSpr = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
			CCCommonUtilsForLua:setSpriteMaxSize(picSpr, 80, false)
			headNode:removeAllChildren()
		    headNode:addChild(picSpr)

		    if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
		        self.m_headImgNode = HFHeadImgNode:call("create")
		        self.m_headImgNode:call("initHeadImgUrl2", headNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 80, true)
		    end
		    local picName = CCCommonUtilsForLua:getPropByIdGroup("lord_image_frame", frameId, "pic_name")
		    local picCount = tonumber(CCCommonUtilsForLua:getPropByIdGroup("lord_image_frame", frameId, "pic_count"))
		    if picName ~= "" and picCount > 0 then

				local frameTable = {}
			    for i=1, picCount do
			    	local path = cc.FileUtils:getInstance():getWritablePath() .. "dresource/" .. picName .. "/" .. picName .. "_" .. tostring(i) 
			        local frame = cc.SpriteFrame:create(path..".png", cc.rect(0, 0, 140, 140))
			        frameTable[i] = frame
			    end
			    local spr = CCLoadSprite:call("createSprite", "")
			    headNode:addChild(spr)
			    local frameAnimation = cc.Animation:createWithSpriteFrames(frameTable, 0.1)
			    local frameAnimate = cc.Animate:create(frameAnimation)
			    local frameRepeat = cc.RepeatForever:create(frameAnimate)
			    spr:stopAllActions()
			    spr:runAction(frameRepeat)
			end
	    else
	    	mSprite:setVisible(true)
			Dprint("ainfo:getName", ainfo:call("getName"))
			-- iconStr = "avatar_zhanshi_" .. ainfo:call("getName") .. ".png"
			iconStr = self:getGoodsIcon(ainfo:call("getItemId"))
		end
	elseif not self:isStore() and AvatarType_Civ == self.father.m_activeWardrobeTag then
		local curRaceType = GlobalData:call("getPlayerInfo"):call("getCivilizationType")
		Dprint("curRaceType", curRaceType)
		for k,v in pairs(self.father.m_storeData[AvatarType_Civ] or {}) do
			dump(v, 'self.father.m_storeData[AvatarType_Civ]')
			local civStatusInfo = AvatarController:call("getAvatarInfoByGoodsId", v)
			if civStatusInfo then
				local statusId = civStatusInfo:call("getStatusId")
				civ = CCCommonUtilsForLua:call("getPropById", tostring(statusId), "civilization_skin")
				Dprint("civ", civ)
				if tonumber(civ) == curRaceType then
					-- iconStr = "avatar_zhanshi_" .. civStatusInfo:call("getName") .. ".png"
					iconStr = self:getGoodsIcon(civStatusInfo:call("getItemId"))
					break
				end
			end
		end
	end

	Dprint("iconStr+++", iconStr)
	if iconStr ~= "avatar_zhanshi_115.png"  then 
		if ainfo == nil or AvatarType_HeadFrame ~= ainfo:call("getAvatarType") then
			headNode:removeAllChildren()
		end
		if _avatarFrame == nil then
			_avatarFrame = CCLoadSprite:call("getSF", iconStr)
		else
			Dprint("iconStraa+++", "avatar_zhanshi_" .. tostring(self:getItemId(dataIndex)) .. ".png")
		end
		-- 默认的皮肤
		if _avatarFrame ~= nil then 
			mSprite:setDisplayFrame(_avatarFrame)	
			mSprite:setVisible(true)	
		end
		CCCommonUtilsForLua:call("setSpriteMaxSize", mSprite, 150, true)
	else
		mSprite:setVisible(false)
		local pic = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("pic")
    	local picVer = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("picVer")
    	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")

    	local picSpr = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
		CCCommonUtilsForLua:setSpriteMaxSize(picSpr, 60, false)
		headNode:removeAllChildren()
	    headNode:addChild(picSpr)

	    if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
	        self.m_headImgNode = HFHeadImgNode:call("create")
	        self.m_headImgNode:call("initHeadImgUrl2", headNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 80, true)
	    end
	end
	
	--【Awen】设置叠加图标
	if CCCommonUtilsForLua:isFunOpenByKey("shop_combine_icon") and _nodeOn then
		_nodeOn:removeAllChildren()
		local as = AvatarController:getInstance().avatarShopConfig
		local sellItemInfo = as and as[self:getItemId(dataIndex)]
		if sellItemInfo and sellItemInfo.combine_icon then
			Dprint("AvatarCell:setCellData", sellItemInfo.combine_icon)
			local _data = string.split(sellItemInfo.combine_icon, ',')
			if _data then
				local _iconName = _data[1]..'.png'
				if CCLoadSprite:call("getSF", _iconName) then
					local _iconSpr = CCLoadSprite:call("createSprite", _iconName)
					_iconSpr:setPosition(cc.p(atoi(_data[2]), atoi(_data[3])))
					_iconSpr:setScale(tonumber(_data[4]) or 0)
					_nodeOn:addChild(_iconSpr)
				end
			end
		end
	end	

	self:refreshUnSeenTag(cellIndex, dataIndex)
end

function AvatarCell:getGoodsIcon(itemId)
	local iconStr = ""
	if itemId then 
	    iconStr = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(itemId), "icon")..".png"
	end
	return iconStr
end

function AvatarCell:refreshUnSeenTag(cellIndex, dataIndex)
	local remindSprite = nil
	if cellIndex == cell_index_1 then
		remindSprite=self.m_remindSprite1
	elseif cellIndex == cell_index_2 then
		remindSprite=self.m_remindSprite2
	elseif cellIndex == cell_index_3 then
		remindSprite=self.m_remindSprite3
	else
		dump("error+++1608")
		return
	end
	remindSprite:setVisible(false)
	if AvatarType_Diamond == self:getAvatarType() then
		local ctl = AvatarController:getInstance()
		local unSeen = ctl:getUnSeenItemInStore(self:getAvatarType())
		remindSprite:setVisible((unSeen and #unSeen > 0) and not ctl:hasSeenItemInStore(self:getItemId(dataIndex)))
		-- self.m_remindSprite1:setVisible(not ctl:hasSeenItemInStore(self:getItemId()))
	end
end

function AvatarCell:isStore(  )
	return self.father.page == PAGE_STORE
end

function AvatarCell:isActive( dataIndex )
	if self:isStore() then
		return dataIndex == self.father.m_activeStoreIndexTable[self.father.m_activeStoreTag]
	end
	return dataIndex == self.father.m_activeWardrobeIndexTable[self.father.m_activeWardrobeTag]
end

function AvatarCell:onEnter(  )
	local function onCellTouched( ref )
		-- self.m_selectedSpr1:setVisible(self.touchCellIndex == cell_index_1)
		-- self.m_selectedSpr2:setVisible(self.touchCellIndex == cell_index_2)
		-- self.m_selectedSpr3:setVisible(self.touchCellIndex == cell_index_3)
		-- local index = ref:getValue()
		-- if self.index == index then
		-- 	self.m_selectedSpr:setVisible(true)
		-- else
		-- 	self.m_selectedSpr:setVisible(false)
		-- end
	end
	local handler1 = self:registerHandler(onCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_AVATARCELL_TOUCHED")

	local function onGetToolChange( ref )
		-- self:setData(self.dataIndex1,self.dataIndex2,self.dataIndex3)
	end
	local handler2 = self:registerHandler(onGetToolChange)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg.tool.change")

	self:onEnterFrame()
	self.entry = self:getScheduler():scheduleScriptFunc(function (  )
        self:onEnterFrame()
    	end, 1.0, false)
end

function AvatarCell:onExit(  )
	dump("AvatarCell:onExit+++")
	self:getScheduler():unscheduleScriptEntry(self.entry)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_AVATARCELL_TOUCHED")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.tool.change")
end

function AvatarCell:onTouchBegan( x, y )
	if avatar_view_ins and not avatar_view_ins:getParent(  ):isVisible(   ) then
		return
	end
	self.touchDataIndex = nil
	self.touchCellIndex = nil
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.boundNode, x, y) == false then
		Dprint("AvatarCell:onTouchBegan not in boundNode")
		return false
	end
	if  not isTouchInside(self.m_selectedSprBg1, x, y) and
		not isTouchInside(self.m_selectedSprBg2, x, y) and
		not isTouchInside(self.m_selectedSprBg3, x, y) then
		Dprint("AvatarCell:onTouchBegan not in m_mainNode")
		return false
	end

	local dataIndex = nil
	local cellIndex = nil
	if self.dataIndex1 and isTouchInside(self.m_selectedSprBg1, x, y) then 
		dataIndex = self.dataIndex1
		cellIndex = cell_index_1
	elseif self.dataIndex2 and isTouchInside(self.m_selectedSprBg2, x, y) then 
		dataIndex = self.dataIndex2
		cellIndex = cell_index_2
	elseif self.dataIndex3 and isTouchInside(self.m_selectedSprBg3, x, y) then 
		dataIndex = self.dataIndex3
		cellIndex = cell_index_3
	else 
		dump("AvatarCell:onTouchBegan error not in any node+++1691")
		return false
	end
	if self:isActive(dataIndex) then
		Dprint("self active")
		local ainfo = self:getAInfo(dataIndex)
		if not ainfo then 
			dump("AvatarCell:onTouchBegan no ainfo+++")
			return false
		end
		if AvatarType_Item ~= ainfo:call("getAvatarType")  and self.m_tipsNode and self.m_tipsNode:isVisible() then
			dump("AvatarCell:onTouchBegan no AvatarType_Item+++")
			 return false
		end
	end
	self.touchDataIndex = dataIndex
	self.touchCellIndex = cellIndex
	return true
end

function AvatarCell:onTouchEnded( x, y )
	dump("AvatarCell:onTouchEnded+++"..x..","..y)
	local dis = 10
	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
		dis = 20
	end
	if (cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis) then
		return
	end
	if not self.touchDataIndex or not self.touchCellIndex then
		dump("error1723+++")
		return
	end
	local itemId = self:getItemId(self.touchDataIndex)
	dump(itemId,"AvatarCell:onTouchEnded itemId+++")
	AvatarController:getInstance():markAsSeen(itemId)

	local remindSprite = nil
	if self.touchCellIndex == cell_index_1 then
		remindSprite = self.m_remindSprite1
	elseif self.touchCellIndex == cell_index_2 then
		remindSprite = self.m_remindSprite2
	
	elseif self.touchCellIndex == cell_index_3 then
		remindSprite = self.m_remindSprite3
	else
		dump("error1737+++")
		return
	end
	remindSprite:setVisible(false)

	Dprint("AvatarCell:onTouchEnded self.touchDataIndex+++ "..self.touchDataIndex, self:isStore())
	self.father:onCellTouched(self.touchDataIndex)
	CCSafeNotificationCenter:call("postNotification", "MSG_AVATARCELL_TOUCHED", CCInteger:create(self.touchDataIndex))
end

function AvatarCell:showBottomNode( bShow )
	dump(bShow,"AvatarCell:showBottomNode+++")
	local pos_y = 0
	if bShow and self.father.touchIndex then 
		self.father:checkTouchIndex(self.father.touchIndex)
		if self.father.touchIndex then 
			pos_y = 300
		else
			dump("error, show but no touchIndex+++1963")
			bShow = false
		end
	end
	self.m_Node1:setPositionY(pos_y)
	self.m_Node2:setPositionY(pos_y)
	self.m_Node3:setPositionY(pos_y)
	self.m_tipsNode:setVisible(bShow)
	if not bShow then 
		self.m_selectNode1:setVisible(false)
		self.m_selectNode2:setVisible(false)
		self.m_selectNode3:setVisible(false)
	else
		self:updateBottomView(self.father.touchIndex)
	end
end

function AvatarCell:updateBottomView( dataIndex )
	-- dump("AvatarCell:updateBottomView+++")
	self.m_btnFumoUse:setEnabled(true)
	self.m_buyButton1:setVisible(false)
	self.m_useButton1:setVisible(false)
	self.m_buyButton2:setVisible(false)
	self.m_useButton2:setVisible(false)
	self.m_checkButton:setVisible(false)
	self.m_nodeFumoBtns:setVisible(false)
	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") and self.father.page == PAGE_WARDROBE then
		self.m_desLabel:setVisible(false)
		self.m_labelDes:setVisible(true)
	else
		self.m_desLabel:setVisible(true)
	end
	self.m_selectNode1:setVisible(self.dataIndex1 == dataIndex)
	self.m_selectNode2:setVisible(self.dataIndex2 == dataIndex)
	self.m_selectNode3:setVisible(self.dataIndex3 == dataIndex)
	if not dataIndex then 
		return 
	end

	local ainfo = self:getAInfo(dataIndex)
	dump(ainfo, "AvatarCell:updateBottomView ainfo+++")
    self.father.ui.m_noLabel:setString("")
    CCCommonUtilsForLua:setButtonTitle(self.m_buyButton1, getLang("164253"))
    CCCommonUtilsForLua:setButtonTitle(self.m_useButton1, getLang("162022"))
    CCCommonUtilsForLua:setButtonTitle(self.m_buyButton2, getLang("164253"))
    CCCommonUtilsForLua:setButtonTitle(self.m_useButton2, _lang("162022"))
    CCCommonUtilsForLua:setButtonTitle(self.m_checkButton, _lang('164006'))
    CCCommonUtilsForLua:setButtonTitle(self.m_btnFumo, getLang("9200684")) --9200684=附魔
    CCCommonUtilsForLua:setButtonTitle(self.m_btnFumoUse, getLang("162022")) 

	local itemId = self:getItemId(self.father.touchIndex)
	dump(itemId, "AvatarCell:updateBottomView itemId+++")
	if not itemId then 
		dump(itemId, "error, AvatarCell:updateBottomView itemId+++")
		return
	end
	
	local toolName = getLang(CCCommonUtilsForLua:getPropById(tostring(itemId), "name"))
	local skin = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "skin")
	if skin then
		toolName = getLang(skin)
	end
	local toolDes = getLang(CCCommonUtilsForLua:getPropById(tostring(itemId), "description"))

	--解决“全部”页签不能正确显示的问题
	self.m_titleLabel:setString(toolName)
	self.m_labelDes:setString(toolDes)
    
	if self.father.page == PAGE_STORE then
		self.m_titleLabel:setString(toolName)
		self.m_labelDes:setString(toolDes)
	else  
		self.m_titleLabel:setString(toolName == "" and getLang("101474") or toolName)
		self.m_labelDes:setString(toolDes == "" and getLang("101474") or toolDes)
	end 
	if ainfo and AvatarType_Item == ainfo:call("getAvatarType") then --AvatarType_Item，奖励的盒子
    	local hasItem = AvatarController.getInstance():isAlreadyHave(itemId)
    	self.m_useButton2:setVisible(hasItem)
    	self.m_buyButton2:setVisible(not hasItem)
    	self.m_checkButton:setVisible(true)
    else
		if self.father.page == PAGE_STORE then
			-- 162013=购买
			if itemId < AvatarType_MAX then
				-- 101474=经典
				-- 101475=开启后，主城场景中和世界场景中的城堡外形改变为经典外形
				toolName = getLang("101474")
				toolDes = getLang("101475")
			else
				local sellItemInfo = AvatarController:getInstance().avatarShopConfig[itemId]
				if sellItemInfo then
					self.m_buyButton1:setVisible(true)
				end
			end
		else
			-- 第一个经典套转 使用后没有穿戴逻辑 找不到 下面的逻辑会返回 在这里默认写死显示的多语言
			-- 生效范围扩展到除“全部”外的其他所有页签
			if self.father.m_activeWardrobeTag ~= AvatarType_None and dataIndex == 1 then
				self.m_labelDes:setString(getLang("101474"))
				self.m_titleLabel:setString(getLang("101474"))
			end

			-- 162022=使用
			if #self.father.m_wardrobeTags == 0 then
				-- 衣柜里没有皮肤
				self.father.ui.m_noLabel:setString(getLang("137941"))
				self.father.ui.m_noLabel:setVisible(true)
			else
				local t = self.father.m_wardrobeData[self.father.m_activeWardrobeTag]
				if #t == 0 then
					-- 衣柜里没有皮肤
					self.father.ui.m_noLabel:setString(getLang("137941"))
					self.father.ui.m_noLabel:setVisible(true)
				else
					if not self.father.m_activeWardrobeTag or not self.father.m_activeWardrobeIndexTable[self.father.m_activeWardrobeTag] then
						return
					end
					local data = self.father.m_wardrobeData[self.father.m_activeWardrobeTag][self.father.m_activeWardrobeIndexTable[self.father.m_activeWardrobeTag]]
					if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
						if data.mark == 0 then
							self.m_labelLike:setString(getLang("350171"))	--350171=设为偏好
						else
							self.m_labelLike:setString(getLang("350199"))	--350199=取消偏好
						end
					end
					
					if data and data.isInBag then
						self.m_useButton1:setEnabled(true)
						self.m_useButton1:setVisible(true)
					else
						if ainfo then
							local actItemId = AvatarController:call("getActiveItemByType", ainfo:call("getAvatarType"))
							-- 判断是否是激活的
							local isActiveItem = actItemId==itemId
							if isActiveItem then
								self.m_useButton1:setVisible(true)
								self.m_useButton1:setEnabled(false)
							else
								self.m_useButton1:setVisible(true)
								self.m_useButton1:setEnabled(true)
							end
							local isSkinCanFuMo = FuMoController:isSkinCanFuMo(tostring(itemId))
							local isYongJiuSkin = data and data:isYongjiuStatus()
							--对于拥有基础属性的外显，增加属性展示
							local hasBaseBuff = AvatarBuffController:getBufListById(itemId)
							-- Dprint("isYongJiuSkin+++", isSkinCanFuMo, isYongJiuSkin)
							if isSkinCanFuMo and isYongJiuSkin then 
								self.currentGoodsId = tostring(itemId)
								self.m_nodeFumoBtns:setVisible(true)
								self.m_useButton1:setVisible(false)
								self.m_desLabel:setVisible(false)
								self.m_labelDes:setVisible(false)
								local curSkinLv = FuMoController:getSkinLv(tostring(itemId))
								self:updateBufs(tostring(itemId), curSkinLv)
								self.m_btnFumoUse:setEnabled(not isActiveItem)
							elseif isYongJiuSkin and next(hasBaseBuff) then
								self.m_desLabel:setVisible(false)
								self.m_labelDes:setVisible(false)
								self.m_nodeFumoBtns:setVisible(true)
								self:updateBufs(tostring(itemId), 0)					
								self.m_btnFumo:setVisible(false)
								self.m_btnFumoUse:setVisible(false)								
							end
						else
							-- 101474=经典
							toolName = getLang("101474")
							toolDes = getLang("101474")
							local actItemId = AvatarController:call("getActiveItemByType", itemId)
							Dprint("werewr", actItemId, itemId)
							if actItemId > 201 then
								self.m_useButton1:setEnabled(true)
								self.m_useButton1:setVisible(true)
							else
								self.m_useButton1:setEnabled(false)
								self.m_useButton1:setVisible(true)
							end
						end
					end
				end
			end
		end
	end
	
	self.m_titleLabel:setString(toolName)
	self.m_desLabel:setString(toolDes)
	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") then
		self.m_labelDes:setString(toolDes)
	end
end

function AvatarCell:updateBufs( goodsId, curSkinLv )
	Dprint("AvatarCell:updateBufs", goodsId, curSkinLv)
	if self.scrollView == nil then
		local scrollView = cc.ScrollView:create()
	    scrollView:setViewSize(self.m_nodeFuMoBufList:getContentSize())
	    scrollView:setPosition(cc.p(0,0))
	    scrollView:setScale(1.0)
	    scrollView:ignoreAnchorPointForPosition(true)
	    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	    self.m_nodeFuMoBufList:addChild(scrollView)
	    self.scrollView = scrollView
	end

	self.scrollView:getContainer():removeAllChildren()
	local cH = self.m_nodeFuMoBufList:getContentSize().height
    local height = 0
    local mainNode = cc.Node:create()

	--城堡自身属性
	if CCCommonUtilsForLua:isFunOpenByKey("dress_effect") then		
		local baseBuff = AvatarBuffController:getBufListById(goodsId)
		
		local content = getLang("176872") --176872=拥有属性（拥有即生效，无需穿戴使用）
		local cell = FuMoBuffInfoCell:create3( content, cc.c3b(236,220,170))
		mainNode:addChild(cell)
		height = height + 30
		cell:setPosition(cc.p(0, 0 - height))

		local index = 1
		for k,v in pairs(baseBuff or {}) do
			local content = getLang(v.dialogId,tostring(v.effValue))
			local cell = FuMoBuffInfoCell:create3(content, cc.c3b(132,233,170))
			mainNode:addChild(cell)
			height = height + 30
			if sizen(baseBuff) == 1 then
				height = height + 30
			end
			cell:setPosition(cc.p(0, 0 - height))
		end

		-- 当前无总加成 9200696=附魔 无
		if #baseBuff == 0 then
			local cell = FuMoBuffInfoCell:create3(getLang("108714"), cc.c3b(132,233,170))	
			mainNode:addChild(cell)
			height = height + 50
			cell:setPosition(cc.p(0, 0 - height))
		end
	else
		--附魔属性
		-- 当前总加成
		local curTotalBuff = FuMoController:getCurTotalBuff(goodsId, tostring(curSkinLv))
		local index = 1
		for k,v in pairs(curTotalBuff) do
			local title = nil
			if index == 1 then
				-- title = getLang('9200294') -- 9200294=当前总加成：
				title = getLang('9200695',tostring(curSkinLv)) --9200695=附魔 Lv{0}
				index = index + 1
			end

			local content = getLang(v.id, v.value)
			local cell = FuMoBuffInfoCell:create(title, content, cc.c3b(132,233,170))

			mainNode:addChild(cell)
			height = height + 30
			if sizen(curTotalBuff) == 1 then
				height = height + 30
			end
			cell:setPosition(cc.p(0, 0 - height))
		end

		-- 当前无总加成 9200696=附魔 无
		if index == 1 then
			local cell = FuMoBuffInfoCell:create(getLang('9200696'), "", cc.c3b(132,233,170))	
			mainNode:addChild(cell)
			height = height + 50
			cell:setPosition(cc.p(0, 0 - height))
		end
	end
    

    self.scrollView:addChild(mainNode)
    mainNode:setPosition(cc.p(0, height))
    self.scrollView:setContentSize(CCSize(self.m_nodeFuMoBufList:getContentSize().width,height))
    self.scrollView:setContentOffset(CCPoint(0, cH - height))
end

function AvatarCell:doUpdate( cellIndex, dataIndex )
	if not dataIndex or not cellIndex then 
		-- dump(dataIndex,"tip,dataIndex2127+++")
		-- dump(cellIndex,"tip,cellIndex1787+++")
		return
	end

	local leftLabel = nil
	if cellIndex == cell_index_1 then
		leftLabel = self.m_leftLabel1
	elseif cellIndex == cell_index_2 then
		leftLabel = self.m_leftLabel2
	
	elseif cellIndex == cell_index_3 then
		leftLabel = self.m_leftLabel3
	else
		dump("error,wrong cellIndex 1800+++")
		return
	end

	local data = self:getData(dataIndex)
	if not data or data.isInBag then
		return
	end
	if data:isYongjiuStatus() then
		-- 101502=永久
		-- self.m_leftLabel1:setString(getLang("101502"))
		return
	end
	local now = GlobalData:call("getWorldTime")
	local left = data.endTime - now
	left = math.max(0, left)
	leftLabel:setString(format_time(left))
end

function AvatarCell:onEnterFrame(  )
	if self:isStore() then
		return
	end
	self:doUpdate(cell_index_1, self.dataIndex1)
	self:doUpdate(cell_index_2, self.dataIndex2)
	self:doUpdate(cell_index_3, self.dataIndex3)
end

return AvatarCell