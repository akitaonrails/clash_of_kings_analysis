-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-02-21 15:43:35
local BlackFriday2019HotItem = class("BlackFriday2019HotItem", cc.Node)
local Bg_Type = {
	["1"] = {"BG_yingxiongpinzhibeiban_bai.png"},
	["2"] = {"BG_yingxiongpinzhibeiban_cheng.png"},
	["3"] = {"BG_yingxiongpinzhibeiban_jin.png"},
	["4"] = {"BG_yingxiongpinzhibeiban_lan.png"},
	["5"] = {"BG_yingxiongpinzhibeiban_lv.png"},
	["6"] = {"BG_yingxiongpinzhibeiban_zi.png"}
}

local Icon_Type = {
	["1"] = {"b5_discount_pack_1.png"},
	["2"] = {"b5_discount_pack_2.png"},
	["3"] = {"b5_discount_pack_3.png"},
}

function BlackFriday2019HotItem:ctor( data, view_ins )
	utils.loadCCB(self,"ccbi/BlackFriday2019HotItem.ccbi")
	self.m_view_ins = view_ins
	-- self.m_buyBtn:addHandleOfControlEvent(handler(self,self.onClick), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

	local iconSize = self.m_libaoPic:getContentSize(  )
	local btn = utils.makeControlBtn( {nil,iconSize}, handler(self,self.onIconClick) )
	self.m_detailBtn = btn
	self.m_itemNode:addChild(btn)
    
	self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self,fontSize = 22})
	-- utils.showALayout( btn, iconSize )
	if data then
		self:refresh(data)
	end
end

function BlackFriday2019HotItem:onIconClick(  )
	-- cclog("onIconClick,,,")
	if utils.isFlagActive(self.m_view_ins, "onIconClick", 1) then
		return
	end
	if self.m_data.exchangeInfo then
		self:showLibaoDetail(self.m_data.exchangeInfo)
	end
end

function BlackFriday2019HotItem:onBuyBtnClick( pSender )
	if utils.delayClickBtn( pSender, 5, true ) then
		return
	end

	if utils.isFlagActive(self.m_view_ins, "onBuyBtnClick", 1) then
		return
	end

	if not self.m_data.exchangeInfo then
		return
	end

	-- cclog("onClick,,,")
	if not table.isNilOrEmpty( self.m_data ) then
		LiBaoController.getInstance():callPayment(self.m_data.exchangeId)
	end
end

function BlackFriday2019HotItem:setType( tType )
	local bgInfo = Bg_Type[tType]
	local sf = utils.getSafeSpriteFrame( bgInfo[1], "blankFrame.png" )
	self.m_bg2:setSpriteFrame(sf)
end

function BlackFriday2019HotItem:setIcon( tType )
	local bgInfo = tonumber(tType) and Icon_Type[tType] or {tType .. '.png'}
	local sf = utils.getSafeSpriteFrame( bgInfo[1], "blankFrame.png" )
	dump(self.m_libaoPic,"m_libaoPic,,,,")
	
	self.m_libaoPic:setSpriteFrame(sf)
	CCCommonUtilsForLua:call('setSpriteMaxSize',self.m_libaoPic,94, true)
end

function BlackFriday2019HotItem:refresh( data )
	self.m_data = data
	local dayLimit = data.playerUseWheel == '0'

	local left,total = data.remainAllServerBuyTimes,data.allServerBuyTimes
	local curBuy,maxBuy = data.remainPlayerBuyTimes,data.playerBuyTimes

	left = math.max(0,tonumber(left))
	curBuy = math.max(0,tonumber(curBuy))

	local eInfo = data.exchangeInfo
	local oriPrice = utils.getDollarStr(eInfo,true)

	local txt_lang1 = "9800108"
	local txt_lang2 = dayLimit and (data.playerRefresh =='3' and "9800107" or "default") or "9800109"
	self.m_txt1:setString(getLang(txt_lang1,'',''))
	self.m_txt2:setString(getLang(txt_lang2,'',''))
	self.m_txt3:setString(oriPrice)
	self.m_txt4:setString(string.format("%s/%s",left,total))
	self.m_txt5:setString(string.format("%s/%s",curBuy,maxBuy))

	local ui_info = string.splitNSep( data.onlyClient, "|;" )

	self.m_buyBtn:setEnabled(( data.state == '1' and (left > 0 and
		curBuy > 0)) or self:getMgrIns():isWhiteListUid() )
	self.m_buyBtn.m_click_state__ = nil
	if self.m_detailBtn then
		self.m_detailBtn.m_click_state__ = nil
	end

	local ds = eInfo and utils.getDollarStr(eInfo) or ""
	if not string.isNilOrEmpty( ds ) then
	--	CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, ds)
		self.m_pLabelPrice:setString(ds)
		
		if  self.payButton then 


			if ds == "" then 
				
				self.payButton:setString(ds,false)
			else 
				local  bullionPrice = math.ceil(tonumber(eInfo.dollar or 0))
				self.payButton:setString(bullionPrice)
			end 
           
        end 
	end

	self:setIcon(table.find( ui_info, function ( cur )
		return cur[1] == "icon"
	end )[2])
	self:setType(table.find( ui_info, function ( cur )
		return cur[1] == "basePic"
	end )[2])

	repeat
		if tonumber(left) < 1 then
			self:setState('soldout')
			break
		end

		if tonumber(curBuy) < 1 then
			self:setState('complete')
			break
		end

		self:setState('normal')
	until true
end

function BlackFriday2019HotItem:getItemSize(  )
	return self.m_bg:getContentSize()
end

function BlackFriday2019HotItem:setState( state_name )
	-- cclog("setState,,,, %s",state_name)
	local normal = state_name == 'normal'
	self.m_tagPic:setVisible( not normal )

	if not normal then
		self.m_tagPic:setSpriteFrame(utils.getSafeSpriteFrame( state_name == 'soldout' and "b5_2019_02.png" or 
			"b5_2019_01.png","blankFrame.png" ))
	end
end

function BlackFriday2019HotItem:mixItem( pLibao )
	local res = pLibao.item
	local equips = pLibao.equipment
	if not string.isNilOrEmpty( equips ) then
		local equip_arr = string.split(equips,"|")
		for i,v in ipairs(equip_arr) do
			equip_arr[i] = equip_arr[i] .. ";1"
		end
		equips = table.concat( equip_arr, "|" )
		res = string.isNilOrEmpty( res ) and equips or string.join( '|', res, equips)
	end

	return res
end

function BlackFriday2019HotItem:showLibaoDetail( pLibao )
	local libao_item = self:mixItem(pLibao)
    local view = Drequire("game.activity.BlackFriday2019.BlackFriday2019Detail"):create(libao_item,
    	pLibao.gold_doller,pLibao)
    PopupViewController:addPopupView(view)
end

function BlackFriday2019HotItem:getMgrIns(  )
	return require("game.activity.BlackFriday2019.BlackFriday2019HotMgr").getInstance()
end

return BlackFriday2019HotItem