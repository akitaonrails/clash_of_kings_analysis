

local SkyCityShopClubCellNode = class("SkyCityShopClubCellNode", cc.Layer)

function SkyCityShopClubCellNode:create(viewSize)
    local view = SkyCityShopClubCellNode.new()
	Drequire("game.SkyCity.Shop.SkyCityShopClubCellNode_ui"):create(view, 0)
	if view:initView(viewSize) == false then
		return nil
	end
  	return view
end

function SkyCityShopClubCellNode:initView(viewSize)
	self:resetView(viewSize)
	self.ctl = Drequire("game.SkyCity.Shop.SkyCityShopController").getInstance()
    return true
end

function SkyCityShopClubCellNode:resetView(viewSize)
	self.ui.m_root:setContentSize(viewSize)
	if viewSize.width > 400 then
		self.ui.m_topBg1:setContentSize(cc.size(viewSize.width/2, 84))
		self.ui.m_topBg2:setContentSize(cc.size(viewSize.width/2, 84))
	else
		self.ui.m_topBg1:setContentSize(cc.size(viewSize.width, 84))
		self.ui.m_topBg2:setContentSize(cc.size(viewSize.width, 84))
	end
	self.ui.m_bottomBg1:setContentSize(cc.size(viewSize.width, 67))
	self.ui.m_bottomBg2:setContentSize(cc.size(viewSize.width, 67))
	self.ui.m_timedes:setContentSize(viewSize.width-50, 30)
	self.ui.m_infoBtn:setPositionX(viewSize.width-30)
	self.ui.m_buyBtn:setPositionX(viewSize.width-80)

	if viewSize.width >= 620 then 
		self.ui.m_buyBtn:setVisible(false)
		self.ui.m_buyBtn1Cell:setVisible(true)
		self.butBtn = self.ui.m_buyBtn1Cell
	else
		self.ui.m_buyBtn:setVisible(true)
		self.ui.m_buyBtn1Cell:setVisible(false)
		self.butBtn = self.ui.m_buyBtn
	end
end

function SkyCityShopClubCellNode:refreshData(data)
	self.data = data
	self:stopUpdateLeftTime()
	self.ui.m_title:setString( getLang(data.name) )
	self.ui.m_peopleNum:setString( getLang("672509", data.peopleNum) )
	self.ui.m_saleNum:setString( getLang("672510", "") )
	self.ui.m_saleNum2:setString( data.saleNum )
	self.ui.m_saleNum2:setPositionX(self.ui.m_saleNum:getPositionX() + self.ui.m_saleNum:getContentSize().width + 3)

	-- if data.status == "2" then
	-- 	local max = tonumber(self.data.applyMax)
    -- 	if max < 0 then
	-- 		self.ui.m_buyNum:setString( getLang("52691805", self.data.applyNum.."/∞") )
	-- 	else
	-- 		self.ui.m_buyNum:setString( getLang("52691805", self.data.applyNum.."/"..self.data.applyMax) )
	-- 	end
	-- else
	-- 	self.ui.m_buyNum:setString( getLang("52691804", self.data.buyNum.."/"..self.data.maxBuyNum))
	-- end

	if self.bg == nil then 
		self.bg = cc.Sprite:create()
		self.bg:setAnchorPoint(ccp(0, 0))
        self.ui.m_bgNode:addChild(self.bg)
	end
	self.m_spArray = string.split(data.bg, "|")
	self.bg:setDisplayFrame(CCLoadSprite:call('loadResource', self.m_spArray[1] .. ".png"))

	self:stopUpdateSprite()
	self.m_changeSprite = nil
	self.leftTime_sp = nil
	local time = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_city_club_shop","k1")
	if time and time ~= "" then 
		self.m_changeSprite = {}
		self.m_changeSprite.num = tonumber(time)
		self.m_changeSprite.index = 1
		self.leftTime_sp = self.m_changeSprite.num
	end 
	if self.m_changeSprite then
		self:startUpdateSprite()
	end

	-- 1.预览 2.申购 3.公布 4.购买 5.结束
	self.leftTime = tonumber(data.nextTime)/1000 - getTimeStamp()
	
	if data.status == "1" then 
		self.leftTimeLang = "672516"
		CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("672521"))
		self.butBtn:setEnabled(false)
	end
	
	if data.status == "2" then 
		self.leftTimeLang = "672517"
		
		if data.apply == "1" then 
			if data.applyMax ~= "-1" and tonumber(data.applyNum) >= tonumber(data.applyMax) then
				self.butBtn:setEnabled(false)
				CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("672522"))
			else
				self.butBtn:setEnabled(true)
				CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("672521"))
			end
		else
			self.butBtn:setEnabled(true)
			CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("672521"))
		end
	end

	if data.status == "3" then 
		self.leftTimeLang = "672518"
		self.butBtn:setEnabled(false)
		if data.apply == "1" then 
			if data.canBuy == "1" then
				CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("176371"))
			else
				CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("176370"))
			end
		else
			CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("672523"))
		end
	end

	if data.status == "4" then 
		self.leftTimeLang = "672519"
		if data.apply == "1" then 
			if tonumber(self.data.maxBuyNum) > tonumber(self.data.buyNum) then 
				self.butBtn:setEnabled(true)
				CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("672524"))
			else
				self.butBtn:setEnabled(false)
				CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("672525"))
			end
		else
			self.butBtn:setEnabled(false)
			CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("672523"))
		end
	end

	if data.status == "5" then 
		self.leftTimeLang = "672520"
		self.ui.m_timedes:setString(getLang(self.leftTimeLang))
		self.butBtn:setEnabled(false)
		if data.apply == "1" then 
			CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("672522"))
		else
			CCCommonUtilsForLua:setButtonTitle( self.butBtn, getLang("672523"))
		end
	end

	if data.status ~= "5" then 
		self:startUpdateLeftTime()
	end
end

function SkyCityShopClubCellNode:startUpdateLeftTime()
    if self.leftTime==nil or self.leftTime<=0 then return end
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    self.entry = scheduleLuaScriptFunc(self, self.updateLeftTime)
    self.ui.m_timedes:setString( getLang(self.leftTimeLang, CC_SECTOA(self.leftTime)) )
end

function SkyCityShopClubCellNode:stopUpdateLeftTime()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function SkyCityShopClubCellNode:startUpdateSprite()
    if self.leftTime_sp == nil or self.leftTime_sp <= 0 then return end
    if self.entry_sp then
        unscheduleLuaScriptFunc(self.entry_sp)
        self.entry_sp = nil
    end
    self.entry_sp = scheduleLuaScriptFunc(self, self.updateSprite)
end

function SkyCityShopClubCellNode:stopUpdateSprite()
    if self.entry_sp then
        unscheduleLuaScriptFunc(self.entry_sp)
        self.entry_sp = nil
    end
end

function SkyCityShopClubCellNode:updateSprite()
    if self.leftTime_sp ~= nil and self.leftTime_sp <= 0 and self.entry_sp ~= nil then 
        self.leftTime_sp = self.m_changeSprite.num
		self.m_changeSprite.index = self.m_changeSprite.index + 1
		if self.m_changeSprite.index > #self.m_spArray then
			self.m_changeSprite.index = 1
		end
		self.bg:setDisplayFrame(CCLoadSprite:call('loadResource', self.m_spArray[self.m_changeSprite.index] .. ".png"))
        return
    end
	if self.ui == nil then 
		if self.entry_sp then
			unscheduleLuaScriptFunc(self.entry_sp)
			self.entry_sp = nil
		end
		return
	end
    self.leftTime_sp = self.leftTime_sp - 1
end

function SkyCityShopClubCellNode:updateLeftTime()
    if self.leftTime ~= nil and self.leftTime <= 0 and self.entry ~= nil then 
        unscheduleLuaScriptFunc(self.entry)
        --倒计时结束，刷新商品列表
		local callback = function(tbl)
			self:refreshData(tbl)
		end
		self.ctl:reqClubDataOnlyOne(self.data.id, self.data.applyNum, self.data.applyMax, callback)
		self.ctl:pushUpdateTipCountMsg()
        return
    end
	if self.ui == nil then 
		if self.entry then
			unscheduleLuaScriptFunc(self.entry)
			self.entry = nil
		end
		return
	end
    self.ui.m_timedes:setString( getLang(self.leftTimeLang, CC_SECTOA(self.leftTime)) )
    self.leftTime = self.leftTime - 1
end

function SkyCityShopClubCellNode:onBuyClick()
	local callback = function(tbl, num)
		self:refreshData(tbl)
		local item_data = {}
		local dialogId = getLang(tbl.name)--getLang(CCCommonUtilsForLua:getPropByIdGroup("goods", tbl.itemId,"name"))
		local key = "52691810"
		if tbl.status == "2" then
			dialogId = dialogId .. " x " .. num
		else
			key = "104918"
			dialogId = dialogId .. " x " .. num
		end
		CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", tostring(tbl.itemId)), "", _lang_1(key, dialogId))
	end
	self.ctl:openClubBuyView(self.data, callback)
end

function SkyCityShopClubCellNode:onInfoClick()
	self.ctl:openClubInfoView(self.data)
end

function SkyCityShopClubCellNode:onCleanup()
	self:stopUpdateLeftTime()
	self:stopUpdateSprite()
end

return SkyCityShopClubCellNode