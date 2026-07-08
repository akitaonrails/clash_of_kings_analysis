local AvatarTagCell = class("AvatarTagCell", function (  )
	return cc.TableViewCell:create()
end)

local PAGE_STORE = 0
local PAGE_WARDROBE = 1

--[[ 标签列表单元格 ]]
function AvatarTagCell:ctor( atype, father)
	self.atype = atype
	self.father = father

	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "AvatarBtnCellEx.ccbi"
	if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") and self.father.page == PAGE_STORE then
		ccbiUrl = "AvatarBtnStoreCell.ccbi"
	end
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end
    self:addChild(node)

	self:setData(atype)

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
end

function AvatarTagCell:setData( atype )
	self.atype = atype
	self:setBActive(self:isActive())
end

function AvatarTagCell:setBActive( b )
	self.m_light:setVisible(b)
	CCCommonUtilsForLua:call("setSpriteGray", self.m_spr, not b)
	local atype = self.atype
	local img = self.father.tagsPic[atype]
	if img and img.icon ~= "" and (not img.fun_on or CCCommonUtilsForLua:call("isFunOpenByKey", img.fun_on)) then 
		-- dump(img.icon,"AvatarTagCell:setBActive+++")
		if img.dialog and img.dialog ~= "" then
			self.m_tLabel:setString(getLang(img.dialog))
		else
			self.m_tLabel:setString("")
		end
		local frame = CCLoadSprite:call("getSF", img.icon)
        if frame then
            -- dump("pic ok+++")
			self.m_spr:setDisplayFrame(frame)
        else
            dump(img.icon, "error: all store cell icon not found+++")
        end
        if self.atype == AvatarType_Diamond or self.atype == AvatarType_Coin then
        	CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_spr, 68, true)
        end
		if b and frame then
			self.father:refresIcon(atype, frame)
		end
	end
end

function AvatarTagCell:isActive(  )
	local activeAType = 0
	if self.father.page == PAGE_STORE then
		activeAType = self.father.m_activeStoreTag
	else
		activeAType = self.father.m_activeWardrobeTag
	end
	return self.atype == activeAType
end

function AvatarTagCell:onEnter(  )
	local function onTagCellTouched( ref )
		local id = ref:getValue()
		self:setBActive(id == self.atype)
	end
	local handler1 = self:registerHandler(onTagCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_AVATARTAGCELL_TOUCHED")

	local function onSeeItem ()
		if AvatarType_Diamond ~= self.atype then
			return
		end
		local unSeen = AvatarController:getInstance():getUnSeenItemInStore(self.atype)
		dump(unSeen, 'onSeeItem')
		self.m_remindSprite:setVisible(unSeen and true or false)
	end
	local handlerOnSeeItem = self:registerHandler(onSeeItem)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerOnSeeItem, "MSG_AVATARCELL_TOUCHED")

	self.m_remindSprite:setVisible(false)
	onSeeItem()
end

function AvatarTagCell:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_AVATARTAGCELL_TOUCHED")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_AVATARCELL_TOUCHED")
end

function AvatarTagCell:onTouchBegan( x, y )
	if avatar_view_ins and not avatar_view_ins:getParent(  ):isVisible(   ) then
		return
	end
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_bg, x, y) == false then
		return false
	end

	if self:isActive() then
		return false
	end
	return true
end

function AvatarTagCell:onTouchEnded( x, y )
	Dprint("AvatarTagCell:onTouchEnded")
	local dis = 10
	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
		dis = 20
	end
	if (cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis) then
		return
	end
	if isTouchInside(self.m_bg, x, y) == false then
		return
	end

	local newAType = self.atype
	local activeIndex = nil
	self.father.touchIndex = nil
	if self.father.page == PAGE_STORE then
		if self.father.m_activeStoreIndexTable then
			activeIndex = self.father.m_activeStoreIndexTable[newAType]
			if activeIndex then 
				if not self.father.m_storeData[newAType] or not self.father.m_storeData[newAType][activeIndex] then
					-- self.father.touchIndex = nil
					dump(index,"error, no store item index found2294+++")
				else
					self.father.touchIndex = activeIndex --设置之前点击的cell
				end
			end
		end
	else
		if self.father.m_activeWardrobeIndexTable then
			activeIndex = self.father.m_activeWardrobeIndexTable[newAType]
			if activeIndex then
				if not self.father.m_wardrobeData[newAType] or not self.father.m_wardrobeData[newAType][activeIndex] then
					-- self.father.touchIndex = nil
					dump(index,"error, no wardrobe item index found2306+++")
				else
					self.father.touchIndex = activeIndex 
				end
			end
		end
	end

	local tv = self.father.m_tableView1
	self.father.m_preve_px = tv:getContentOffset().x
	self.father.touchedAvatarType = self.father.touchedAvatarType or newAType
	CCSafeNotificationCenter:call("postNotification", "MSG_AVATARTAGCELL_TOUCHED", CCInteger:create(newAType))
	local logKeys = {
		[98] = "DiamondPage",
		[99] = "MysteriousShardPage",
		[199] = "GoldPage"
	}
	if logKeys[newAType] then
		LogController:sendBiEvent("AvatarShop", {tag = logKeys[newAType],uid=PlayerInfoController:getUid(), time=getTimeStamp()})
	end
end

return AvatarTagCell