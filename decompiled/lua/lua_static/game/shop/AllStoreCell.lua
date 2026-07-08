local AllStoreCell = class("AllStoreCell", function()
    return cc.Layer:create()
end)

function AllStoreCell:create(idx)
    local ret = AllStoreCell.new()
    require("game.shop.AllStoreCell_ui"):create(ret)
    return ret
end

function AllStoreCell:refreshCell(info , idx)
    if nil == info then 
        return
    end
	self.m_info = info

	local name = ""
	if self.m_info.dialog then 
        name = self.m_info.dialog 
		self.ui.m_nameLabel:setString(getLang(name))
	end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_enterButton, getLang("105850"))
	if self.m_info.icon then
		local pic = CCLoadSprite:call("createSprite", self.m_info.icon)
		local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pic)
		self.ui.m_picSprite:setSpriteFrame(sf)
		self.ui.m_picSprite:setScale(1.0)
	end
    if tonumber(self.m_info.show) < 0 then 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_enterButton, getLang("146337")) -- 未开放
        self.ui.m_enterButton:setEnabled(false)
    else
        self.ui.m_enterButton:setEnabled(true)
    end
	if nil == self.m_info.type then 
		return
	end
	self.m_type = tonumber(self.m_info.type)
end

function AllStoreCell:onEnterClick(  )
    if nil == self.m_type then 
        return
    end
	if self.m_type == 10 then -- 背包商店
		local dict = CCDictionary:create()
        dict:setObject(CCString:create("StoreView"), "name")
        LuaController:call("openPopViewInLua", dict)
	elseif self.m_type == 11 then -- 王国商店（未开放）
	elseif self.m_type == 12 then -- 联盟商店
		local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceShopView"), "name")
        LuaController:call("openPopViewInLua", dict)
	elseif self.m_type == 13 then -- SVIP商店
		local view = require("game.Vip.VipStoreView"):create()
        PopupViewController:addPopupInView(view)
    elseif self.m_type == 14 then -- 军衔商店
    	local view = myRequire("game.MilitaryRank.ArmedItemsShopEnterView").create()
        PopupViewController:call("addPopupInView", view)
    elseif self.m_type == 15 then -- 皮肤商店
		local AvatarViewEx = Drequire("game.avatar.AvatarViewEx")
		local view = AvatarViewEx.create()
		PopupViewController:call("addPopupInView", view)
    elseif self.m_type == 16 then -- 道具兑换（未开放）
    elseif self.m_type == 17 then -- 神迹商店
    	local view = require("game.NeutralLand.NeutralShop.NeutralShopView"):create()
        PopupViewController:addPopupInView(view)
   	elseif self.m_type == 18 then -- 龙商店
   		local view = require("game.dragon.DragonShopView"):create()
   		PopupViewController:addPopupInView(view)
   	elseif self.m_type == 19 then -- 金币团购（未开放）
   	elseif self.m_type == 20 then -- 声望商店
   		local view = require("game.civilization.prestige.CivilizationShopView"):create()
        PopupViewController:addPopupInView(view)
   	elseif self.m_type == 21 then -- 活动商店（未开放）	
   	end
end

return AllStoreCell