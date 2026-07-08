
local DressIntroductionCell = class("DressIntroductionCell", function()
    return cc.Layer:create()
end)
local FuMoBuffInfoCell = Drequire('game.FuMo.FuMoBuffInfoCell')
function DressIntroductionCell:create(idx)
	local ret = DressIntroductionCell.new()
	Drequire("game.DressIntroduction.DressIntroductionCell_ui"):create(ret)
    ret:initSelf()    
    return ret
end

function DressIntroductionCell:initSelf( ... )
	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
	self:registerScriptTouchHandler(onTouch)
	if self.scrollView == nil then
		local scrollView = cc.ScrollView:create()
	    scrollView:setViewSize(self.ui.m_nodeFuMoBufList:getContentSize())
	    scrollView:setPosition(cc.p(0,0))
	    scrollView:setScale(1.0)
	    scrollView:ignoreAnchorPointForPosition(true)
	    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	    self.ui.m_nodeFuMoBufList:addChild(scrollView)
	    self.scrollView = scrollView
	end
end

function DressIntroductionCell:getToolInfo( toolId )
	local toolCount = ToolController:getToolCount(toolId)
	local toolName = ""
	local toolDes = ""
	
	toolName = getLang(CCCommonUtilsForLua:getPropById(tostring(toolId), "name"))
	toolDes = getLang(CCCommonUtilsForLua:getPropById(tostring(toolId), "description"))
	return toolCount,toolName,toolDes
end

function DressIntroductionCell:updateCellBottomInfo( iconIdx )
	-- dump(iconIdx,"updateCellBottomInfo+++")
	self.ui.m_useBtn:setEnabled(false)
	self.ui.m_fumoBtn:setVisible(false)
	if self.info[iconIdx] then
		self.currentGoodsId = self.info[iconIdx].goods_id

		-- dump(self.info[iconIdx],"updateCellBottomInfo+++")
		local toolCount,toolName,toolDes = self:getToolInfo(self.info[iconIdx].goods_id)
		if self.info[iconIdx].newName then 
			toolName = self.info[iconIdx].newName
		end
		if self.info[iconIdx].can_dress or self.info[iconIdx].already_dress then
			self.ui.m_useBtn:setEnabled(true)
		end
		--CCCommonUtilsForLua:getPropById(self.info[iconIdx].status_id, "isForever")
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("9401042")) --使用
		if self.info[iconIdx].already_dress then 
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("9200251")) --装扮
			local curGoodsId = atoi(self.info[iconIdx].goods_id)
			local ainfo = AvatarController:call("getAvatarInfoByGoodsId", curGoodsId)
			if ainfo then
				local actItemId = AvatarController:call("getActiveItemByType", ainfo:call("getAvatarType")) 
				if actItemId == curGoodsId then
					CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("52132243")) --52132243=已装扮
					self.ui.m_useBtn:setEnabled(false)
				end
			end
			local isSkinCanFuMo = FuMoController:isSkinCanFuMo(self.currentGoodsId)
			self.ui.m_fumoBtn:setVisible(isSkinCanFuMo) --附魔
		end
		-- self.ui.m_labelTip1:setVisible(self.info[iconIdx].already_dress ~= true)
		self.ui.m_labelTip2:setString(toolDes or "")
		self.ui.m_labelTip3:setString(toolName or "")
		self.ui.m_labelTip4:setVisible(self.info[iconIdx].already_dress ~= true)
		--self.ui.m_labelTip4:setPositionX(self.ui.m_labelTip3:getPositionX()+self.ui.m_labelTip3:getContentSize().width)
		
		local txtTip4 = getLang("9200253"); --9200253 =（未获得）
		local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.info[iconIdx].goods_id))
		if tinfo and tinfo:call("getCNT") > 0 and self.info[iconIdx].can_dress then
			txtTip4 = getLang("103011") 	--103011 =（未激活）
		end
		self.ui.m_labelTip4:setString(txtTip4)
	end
end

function DressIntroductionCell:setIconToGray( iconNode , bGray)
	local vecChildren = iconNode:getChildren()
	if vecChildren and #vecChildren > 0 then 
		for i=1, #vecChildren do 
			local node = vecChildren[i]
			if node then
				CCCommonUtilsForLua:setSpriteGray(node, bGray)
			end
		end
	end
end

function DressIntroductionCell:refreshCell(info , idx)
	-- dump(info,"DressIntroductionCell:refreshCell+++"..idx)
    if nil == info then 
        return
    end
    self.info = info
    self.cellIdx = idx
    -- self.ui.m_labelTip1:setString(getLang("9200254")) --9200254=使用该装扮的永久道具，可点亮图标
    self.ui.m_labelTip2:setString("")
    self.ui.m_labelTip3:setString("")
    self.ui.m_labelTip4:setString("")
	self.ui.m_fumoBtn:setVisible(false)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_fumoBtn, getLang("9200684")) --9200684=附魔
		
	local function isTouchInsideFun( infos )
		for k,v in pairs(infos) do 
			if v.isTouchInside == true then
				return true,k
			end
		end
		return false
	end

	local bigcell,iconIdx = isTouchInsideFun(self.info)
	if bigcell then
		self:setContentSize(606, 410)
		self.ui.m_itemsNode:setPositionY(276)
		self.ui.m_desNode:setVisible(true)
		self.ui.m_arrowSpr:setPositionX(93+150*(iconIdx-1))
		self:updateCellBottomInfo(iconIdx)
		self:addBuffCell()
	else
		self:setContentSize(606, 150)
		self.ui.m_itemsNode:setPositionY(0)
		self.ui.m_desNode:setVisible(false)
	end

	for k=1,4 do 
		if self.info[k] then
			self.ui["m_picNode"..k]:removeAllChildren() 
			self.ui["m_picNode"..k]:setVisible(true)
			self.ui["m_itemNode"..k]:setVisible(true)
			self.ui["m_nodeFumo"..k]:setVisible(false)

			local toolCount,toolName,toolDes = self:getToolInfo(self.info[k].goods_id)
			local itemData = { type = 0, itemId = self.info[k].goods_id, num = toolCount or 0}
    		-- itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode
    		LibaoCommonFunc.createItemInfoShow(itemData, self.ui["m_picNode"..k], 130)--, nil, self.ui["m_numLabel"..k])
    		
			if not self.info[k].already_dress then 
    			self:setIconToGray(self.ui["m_picNode"..k],true)
    		else
				local isSkinCanFuMo = FuMoController:isSkinCanFuMo(self.info[k].goods_id)
    			self.ui["m_nodeFumo"..k]:setVisible(isSkinCanFuMo) 
    			if isSkinCanFuMo then 
    				local lv = FuMoController:getSkinLv(self.info[k].goods_id) 
					self.ui["m_labelFumo"..k]:setString(getLang("102272", tostring(lv))) --附魔等级 102272=Lv{0}
    			end
    		end
    		if self.info[k].can_dress then
    			self.ui["m_sprRedPt"..k]:setVisible(true)
    		else
    			self.ui["m_sprRedPt"..k]:setVisible(false)
    		end
    		if self.info[k].exp and self.info[k].exp ~= "" and DressIntroductionController:isDressBufOpen() then 
    			self.ui["m_pScoreNode"..k]:setVisible(true)
    			self.ui["m_numLabel"..k]:setString(self.info[k].exp)
    			self.ui["m_sprScore"..k]:setDisplayFrame(CCLoadSprite:call("loadResource", "tujianjifen.png"))
    		else
    			self.ui["m_pScoreNode"..k]:setVisible(false)
    		end

    		local sf = CCLoadSprite:call("getSF", "tujianjifen.png")
		    if sf == nil then
		        self.ui["m_sprScore"..k]:setVisible(false)
		    else
		        self.ui["m_sprScore"..k]:setVisible(true)
		    end
    	else
    		self.ui["m_picNode"..k]:removeAllChildren()
    		self.ui["m_itemNode"..k]:setVisible(false)
    		self.ui["m_sprRedPt"..k]:setVisible(false)
		end
	end
end

function DressIntroductionCell:lightItem( strItemId )
	-- dump(self.info,"self.info+++")
	for k=1,4 do 
		if self.info[k] and self.info[k].goods_id == strItemId then
			-- dump(strItemId,"find item+++")
			self.info[k].can_dress = false
			self.info[k].already_dress = true
    		self.ui["m_sprRedPt"..k]:setVisible(false)
    		self:setIconToGray(self.ui["m_picNode"..k], false)
    		self:updateCellBottomInfo(k)
			return
		end
	end
end

--附魔
function DressIntroductionCell:onClickFuMoBtnClick( )
    local tblParams = {mainViewId="FuMoView", goodsId=self.currentGoodsId}
    local JumpPageController = Drequire("game.JumpPageController")
	JumpPageController:jump2CommonPage( tblParams )	
end

function DressIntroductionCell:onClickUseBtnClick( )
	-- dump(self.info,"DressIntroductionCell:onClickUseBtnClick+++")
	function getTouchItem( ... )
		for k,v in pairs(self.info) do 
			if v.isTouchInside then 
				return v
			end
		end
		return nil
	end
	local item = getTouchItem()
	if not item then 
		return 
	end

	local itemId = tonumber(item.goods_id)
	local toolInfo = ToolController:call("getToolInfoForLua", itemId)
	if not toolInfo then
        return
    end
	local itemName = toolInfo:call("getName")
	local avatarType = toolInfo:getProperty("type2")
	local ainfo = AvatarController:getInstance():call("getAvatarInfoByGoodsId", itemId)
	if ainfo then
		-- 二次确认下type
		avatarType = ainfo:call("getAvatarType")
	end
	local skinScaleMgrIns = require('game.skinScale.SkinScaleMgr').getInstance()
	if avatarType and skinScaleMgrIns:checkIsSkinScaleType(avatarType) 
	and skinScaleMgrIns:checkIsAllMatchStatus() then
		local function func()
			self:useAvatar( item )
		end
		YesNoDialog:call("show", getLang("52132231", itemName), cc.CallFunc:create(func))
	else
		self:useAvatar( item )
	end
end

function DressIntroductionCell:useAvatar( item )
	if self.info.dressIntroductionView then 
		self.info.dressIntroductionView.reqDressIntroductionCell = self
		self.info.dressIntroductionView.isWaitToolDataChanged = true
	end

	if item.already_dress then 
		local ainfo = AvatarController:call("getAvatarInfoByGoodsId", tonumber(item.goods_id))
		if ainfo then
			AvatarController:call("startActiveAvatar", ainfo:call("getStatusId"))
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200257")) --9200257=装扮成功
		end
	elseif item.can_dress then
		local itemId = tonumber(item.goods_id)
		if (not DressIntroductionController:isDressBufOpen()) or item.exp==nil or item.exp=="" then
			ToolController:call("useTool", itemId, 1, true, false)
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200256")) --9200256=激活图鉴成功
		else
			DressIntroductionController:reqLightDressItem(itemId)
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200252", tonumber(item.exp)) ) --激活图鉴成功\n获得{0}积分
		end
	end
	self.ui.m_useBtn:setEnabled(false)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("52132243")) --52132243=已装扮
end

function DressIntroductionCell:onDesClicked()
    CCCommonUtilsForLua:call("flyText", getLang("9200288")) 
end

function DressIntroductionCell:onTouchBegan( x, y )
	-- MyPrint("DressIntroductionCell:onTouchBegan+++")
	self.touchItemIndex = -1
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.ui.m_picBG1, x ,y) then
		self.touchItemIndex = 1
	end
	if isTouchInside(self.ui.m_picBG2, x ,y) then
		self.touchItemIndex = 2
	end
	if isTouchInside(self.ui.m_picBG3, x ,y) then
		self.touchItemIndex = 3
	end
	if isTouchInside(self.ui.m_picBG4, x ,y) then
		self.touchItemIndex = 4
	end
	return false
end

function DressIntroductionCell:onTouchMoved(x, y)
    -- dump(" DressIntroductionCell:onTouchMoved+++")

end

function DressIntroductionCell:onTouchEnded( x, y )
	-- dump(self.touchItemIndex,"DressIntroductionCell:onTouchEnded+++")
	
end

--添加皮肤属性信息
function DressIntroductionCell:addBuffCell()
	self.scrollView:getContainer():removeAllChildren()
	local cH = self.ui.m_nodeFuMoBufList:getContentSize().height
    local height = 0
    local mainNode = cc.Node:create()
	if CCCommonUtilsForLua:isFunOpenByKey("dress_effect") then		
		local baseBuff = AvatarBuffController:getBufListById(self.currentGoodsId)		
		local index = 1
		for k,v in pairs(baseBuff or {}) do
			local content = getLang(v.dialogId,tostring(v.effValue))
			local cell = FuMoBuffInfoCell:create4(content,cc.c3b(132,233,170))
			mainNode:addChild(cell)
			height = height + 30
			if sizen(baseBuff) == 1 then
				height = height + 30
			end
			cell:setPosition(cc.p(0, 0 - height))
		end
	end
	self.scrollView:addChild(mainNode)
    mainNode:setPosition(cc.p(0, height))
    self.scrollView:setContentSize(CCSize(self.ui.m_nodeFuMoBufList:getContentSize().width,height))
	self.scrollView:setContentOffset(CCPoint(0, cH - height))

end

return DressIntroductionCell