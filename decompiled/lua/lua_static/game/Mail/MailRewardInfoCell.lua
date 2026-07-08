local MailRewardInfoCell = class("MailRewardInfoCell", function()
    return cc.Layer:create()
end)

MailRewardInfoCell.__index = MailRewardInfoCell

function MailRewardInfoCell:create(param)
    local ret = MailRewardInfoCell.new()
    if ret:init(param) == false then
    	return nil
    end
    return ret
end

function MailRewardInfoCell:init(param)
	--初始化界面
	MyPrint("MailRewardInfoCell init start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/NEW_MailRewardInfoCell.ccbi"

  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("MailRewardInfoCell loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
	self:addChild(nodeccb)
    registerNodeEventHandler(self)
    dump(param)
	self.m_type = param.type --奖励类型
    self.m_itemId = param.itemId --奖励配置ID
    self.m_num = param.num --奖励数量
    self.m_status = param.status --奖励状态

	self:refreshView()

	return true
end

function MailRewardInfoCell:refreshView()
    local nameStr = ""
    if self.m_type == RewardTypeConfig.R_GOODS then
        MyPrint("MailRewardInfoCell:refreshView type is R_GOODS")
        CCCommonUtilsForLua:call("createGoodsIcon", self.m_itemId, self.m_picNode, CCSize(94, 94))
        nameStr = CCCommonUtilsForLua:call("getNameById", tostring(self.m_itemId))
        if self.m_status == 1 and self.m_picNode:getChildByTag(99) then
            self.m_picNode:getChildByTag(99):setColor(cc.c3b(90,85,81))
        end
    elseif self.m_type == RewardTypeConfig.R_GENERAL then
        MyPrint("MailRewardInfoCell:refreshView type is R_GENERAL")
        nameStr = CCCommonUtilsForLua:call("getNameById", tostring(self.m_itemId))
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId))
        local sf = CCLoadSprite:call("getSF", pic)
        if sf == nil then
            pic = "no_iconFlag.png"
        end

        local spr = CCLoadSprite:call("createSprite", pic)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 94, true)
        self.m_picNode:addChild(spr)
        spr:setTag(99)
        if self.m_status == 1 then
            spr:setColor(cc.c3b(90,85,81))
        end
    elseif self.m_type == RewardTypeConfig.R_EQUIP then
        MyPrint("MailRewardInfoCell:refreshView type is R_EQUIP")
        nameStr = CCCommonUtilsForLua:call("getNameById", tostring(self.m_itemId))
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId))
        local sf = CCLoadSprite:call("getSF", pic)
        if sf == nil then
            pic = "no_iconFlag.png"
        end

        local spr = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 94, true)
        local picBg = ""
        local eInfo = EquipmentController:call("getEquipInfoById", tonumber(self.m_itemId))
        if eInfo ~= nil then
            picBg = CCCommonUtilsForLua:call("getToolBgByColor", eInfo:call("getColor"))
        end

        if picBg ~= "" then
            local sprBg = CCLoadSprite:call("createSprite", picBg)
            CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 85, true)
            self.m_picNode:addChild(sprBg)
        end
        self.m_picNode:addChild(spr)
        spr:setTag(99)
        if self.m_status == 1 then
            spr:setColor(cc.c3b(90,85,81))
        end
    else
        MyPrint("MailRewardInfoCell:refreshView type is other")
        nameStr = RewardController:call("getNameByType", tonumber(self.m_type))
        local pic = RewardController:call("getPicByType", tonumber(self.m_type), -1)
        local sf = CCLoadSprite:call("getSF", pic)
        if sf == nil then
            pic = "no_iconFlag.png"
        end

        local spr = CCLoadSprite:call("createSprite", pic)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 94, true)
        self.m_picNode:addChild(spr)
        spr:setTag(99)
        if self.m_status == 1 then
            spr:setColor(cc.c3b(90,85,81))
        end
    end

    self.m_nameText:setString(nameStr)
    self.m_numText:setString(tostring(self.m_num))
end

function MailRewardInfoCell:refreshStatus()
    if self.m_picNode:getChildByTag(99) then
        self.m_picNode:getChildByTag(99):setColor(cc.c3b(90,85,81))
    end
end

function MailRewardInfoCell:onEnter()
    local function onRefresh( ref )
        self:refreshStatus()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "mail_reward_get")
end

function MailRewardInfoCell:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "mail_reward_get")
end

return MailRewardInfoCell