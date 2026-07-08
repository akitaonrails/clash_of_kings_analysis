local MailDragonInfoCell = class("MailDragonInfoCell", function()
    return cc.Layer:create()
end)

MailDragonInfoCell.__index = MailDragonInfoCell

function MailDragonInfoCell:create(param)
    local ret = MailDragonInfoCell.new()
    if ret:init(param) == false then
    	return nil
    end
    return ret
end

function MailDragonInfoCell:init(param)
	--初始化界面
	MyPrint("MailDragonInfoCell init start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/NEW_MailArmyInfoCell.ccbi"

  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("MailDragonInfoCell loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
	self:addChild(nodeccb)

	self.m_itemId = param.itemId --龙配置id
    self.m_intimacy = param.intimacy -- 龙友好度
    self.m_skinId = param.skinId or "" --龙皮肤
    -- self.m_nameText:setBMFontFilePath("Arial_Bold_Regular.fnt");
    -- self.m_numText:setBMFontFilePath("Arial_Bold_Regular.fnt");

	self:refreshView()

	return true
end

function MailDragonInfoCell:refreshView()
    local baseId = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "base_id")
    self.m_nameText:setString(CCCommonUtilsForLua:call("getNameById", baseId))
    
    self.m_numText:setString(getLang("164330", "0%"))
    if self.m_intimacy > 0 then
        local intimacyTotal = tonumber(CCCommonUtilsForLua:call("getPropById", self.m_itemId, "friendship"))
        if intimacyTotal > 0 then
            local per = self.m_intimacy * 100 / intimacyTotal
            local perStr = string.format("%.2f", per).."%"
            self.m_numText:setString(getLang("164330", perStr))
        end
    end

    local lvStr = "Lv."..(CCCommonUtilsForLua:call("getPropById", self.m_itemId, "level"))
    local pic = CCCommonUtilsForLua:call("getPropById", baseId, "head_icon")..".png"

    --龙皮肤
    if self.m_skinId and self.m_skinId ~= "" then
        local _dict = CCDictionary:create()
        _dict:setObject(CCString:create(self.m_skinId),"skinId")
        local DragonSkinManager = Drequire("game.NewDragon.DragonSkin.DragonSkinManager")
        DragonSkinManager:setSkinBaseInfo(_dict)
        local _data = dictToLuaTable(_dict)
        if _data.name then
            dragonName = _data.name
            self.m_nameText:setString(getLang(dragonName))
        end
        if _data.head_icon then
            pic = _data.head_icon..".png"            
        end
    end

    local levelLabel = cc.Label:createWithSystemFont(lvStr, "Helvetica", 18, cc.size(0.0,0))
    levelLabel:setColor(cc.c3b(236,198,88))
    self.m_levelNode:addChild(levelLabel)
    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
    self.m_headPicNode:addChild(spr)
end

return MailDragonInfoCell