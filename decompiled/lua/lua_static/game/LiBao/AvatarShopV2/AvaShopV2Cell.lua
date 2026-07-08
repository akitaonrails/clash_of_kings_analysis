--新兑换商城的cell
local superClass = Drequire("game.avatar.AvatarCell")
local AvaShopV2Cell = class("AvaShopV2Cell", superClass)

local FuMoBuffInfoCell = Drequire('game.FuMo.FuMoBuffInfoCell')
local SkinScaleMgrIns = require('game.skinScale.SkinScaleMgr').getInstance()
local cell_index_1 = 1
local cell_index_2 = 2
local cell_index_3 = 3

local PAGE_STORE = 0
local PAGE_WARDROBE = 1

--覆盖AvatarCell的ctor
function AvaShopV2Cell:ctor( idx1,idx2,idx3, father, boundNode )
	self.dataIndex1 = idx1
	self.dataIndex2 = idx2
	self.dataIndex3 = idx3
	self.father = father
	self.boundNode = boundNode
	self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "AvaShopV2Cell.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end
    self:addChild(node)

    self.touchLayer = cc.Layer:create()
	self.m_touchLayer:addChild(self.touchLayer)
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

--覆盖avatarcell里的此方法
function AvaShopV2Cell:showBottomNode( bShow )	
	-- local pos_y = 0
	if bShow and self.father.touchIndex then 
		self.father:checkTouchIndex(self.father.touchIndex)
		if self.father.touchIndex then 
			-- pos_y = 300
		else
			-- dump("error, show but no touchIndex+++1963")
			bShow = false
		end
	end
	-- self.m_Node1:setPositionY(pos_y)
	-- self.m_Node2:setPositionY(pos_y)
	-- self.m_Node3:setPositionY(pos_y)
	-- self.m_tipsNode:setVisible(bShow)
	self.m_tipsNode:setVisible(false)
	if not bShow then 
		self.m_selectNode1:setVisible(false)
		self.m_selectNode2:setVisible(false)
		self.m_selectNode3:setVisible(false)
	else
		self:updateBottomView(self.father.touchIndex)
	end
	-- dump(self.father.touchIndex,"AvaShopV2Cell:showBottomNode:")	
end

function AvaShopV2Cell:setData( idx1,idx2,idx3 )
	self.super.setData(self,idx1,idx2,idx3)
	isNew = self.super.getIsNew() 
	if isNew[1] then
		self.m_remindSprite1:setVisible(true)
		self.m_new1:setString("New")
		
	end
	if isNew[2] then
		self.m_remindSprite2:setVisible(true)
		self.m_new2:setString("New")
	end
	if isNew[3] then
		self.m_remindSprite3:setVisible(true)
		self.m_new3:setString("New")
	end
	self:SetBtn( idx1,idx2,idx3 )
end

function AvaShopV2Cell:SetBtn( idx1,idx2,idx3 )
	
	self.m_buyGiftBtn1:setVisible(false)
	self.m_buyGiftBtn2:setVisible(false)
	self.m_buyGiftBtn3:setVisible(false)
	self.m_useGiftBtn1:setVisible(false)
	self.m_useGiftBtn2:setVisible(false)
	self.m_useGiftBtn3:setVisible(false)
	self.m_buySkinBtn1:setVisible(false)
	self.m_buySkinBtn2:setVisible(false)
	self.m_buySkinBtn3:setVisible(false)
	self.m_useSkinBtn1:setVisible(false)
	self.m_useSkinBtn2:setVisible(false)
	self.m_useSkinBtn3:setVisible(false)
	self.m_goldNode1:setVisible(false)
	self.m_goldNode2:setVisible(false)
	self.m_goldNode3:setVisible(false)

	for i=1,3 do
		if i == 1 then
			self:SetBtnIndex(i,idx1)
		elseif i == 2 then
			self:SetBtnIndex(i,idx2)
		elseif i == 3 then
			self:SetBtnIndex(i,idx3)
		end
	end

end

function AvaShopV2Cell:SetBtnIndex( i, dataIndex )
	if dataIndex == nil then
		return
	end
	local ainfo = self:getAInfo(dataIndex)
	local itemId = self:getItemId(dataIndex)
	CCCommonUtilsForLua:setButtonTitle(self["m_useGiftBtn"..i], getLang("162022"))
	CCCommonUtilsForLua:setButtonTitle(self["m_useSkinBtn1"..i], _lang("162022"))
	if ainfo and AvatarType_Item == ainfo:call("getAvatarType") then --AvatarType_Item，奖励的盒子
		local hasItem = AvatarController.getInstance():isAlreadyHave(itemId)
		self["m_useGiftBtn"..i]:setVisible(hasItem)
    	self["m_buyGiftBtn"..i]:setVisible(not hasItem)
		self["m_goldNode"..i]:setVisible(not hasItem)
	else
		if self.father.page == PAGE_STORE then
			-- 162013=购买
			if itemId < AvatarType_MAX then
				-- 101474=经典
				-- 101475=开启后，主城场景中和世界场景中的城堡外形改变为经典外形
				-- toolName = getLang("101474")
				-- toolDes = getLang("101475")
			else
				local sellItemInfo = AvatarController:getInstance().avatarShopConfig[itemId]
				if sellItemInfo then
					self["m_buySkinBtn"..i]:setVisible(true)
					self["m_goldNode"..i]:setVisible(true)
				end
			end
		end
	end
end

function AvaShopV2Cell:onBuyGiftClick1()
	-- dump(self.dataIndex1,"AvaShopV2Cell:11111")
	self.father.touchIndex = self.dataIndex1
	self:onBuyButton2Click()
end

function AvaShopV2Cell:onBuyGiftClick2()
	-- dump(self.dataIndex2,"AvaShopV2Cell:22222")
	self.father.touchIndex = self.dataIndex2
	self:onBuyButton2Click()
end

function AvaShopV2Cell:onBuyGiftClick3()
	-- dump(self.dataIndex3,"AvaShopV2Cell:33333")
	self.father.touchIndex = self.dataIndex3
	self:onBuyButton2Click()
end

function AvaShopV2Cell:onUseGiftClick1()
	self.father.touchIndex = self.dataIndex1
	self:onUseButton2Click()
end

function AvaShopV2Cell:onUseGiftClick2()
	self.father.touchIndex = self.dataIndex2
	self:onUseButton2Click()
end

function AvaShopV2Cell:onUseGiftClick3()
	self.father.touchIndex = self.dataIndex3
	self:onUseButton2Click()
end

function AvaShopV2Cell:onBuySkinClick1()
	self.father.touchIndex = self.dataIndex1
	self:onBuyButton1Click()
end

function AvaShopV2Cell:onBuySkinClick2()
	self.father.touchIndex = self.dataIndex2
	self:onBuyButton1Click()
end

function AvaShopV2Cell:onBuySkinClick3()
	self.father.touchIndex = self.dataIndex3
	self:onBuyButton1Click()
end

function AvaShopV2Cell:onUseSkinClick1()
	self.father.touchIndex = self.dataIndex1
	self:onUseButton1Click()
end

function AvaShopV2Cell:onUseSkinClick2()
	self.father.touchIndex = self.dataIndex2
	self:onUseButton1Click()
end

function AvaShopV2Cell:onUseSkinClick3()
	self.father.touchIndex = self.dataIndex3
	self:onUseButton1Click()
end

return AvaShopV2Cell