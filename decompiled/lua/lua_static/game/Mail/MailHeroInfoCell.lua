local MailHeroInfoCell = class("MailHeroInfoCell", function()
    return cc.Layer:create()
end)

MailHeroInfoCell.__index = MailHeroInfoCell

function MailHeroInfoCell:create(param)
    local ret = MailHeroInfoCell.new()
    if ret:init(param) == false then
    	return nil
    end
    return ret
end

function MailHeroInfoCell:init(param)
	--初始化界面
	MyPrint("MailHeroInfoCell init start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/NEW_MailArmyInfoCell.ccbi"

  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("MailHeroInfoCell loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
	self:addChild(nodeccb)

	self.m_itemId = param.itemId --英雄配置id
    self.m_level = param.level --英雄等级
    self.m_skinId = param.skinId -- 英雄皮肤

    -- self.m_nameText:setBMFontFilePath("Arial_Bold_Regular.fnt");
    -- self.m_numText:setBMFontFilePath("Arial_Bold_Regular.fnt");

	self:refreshView()

	return true
end

function MailHeroInfoCell:refreshView()
    local title = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", self.m_itemId, "title"))
    local name = CCCommonUtilsForLua:call("getNameById", self.m_itemId)
    title = title.." "..name
    self.m_nameText:setString(title)

    local lvStr = "Lv."..tostring(self.m_level)
    local levelLabel = cc.Label:createWithSystemFont(lvStr, "Helvetica", 18, cc.size(0.0,0))
    levelLabel:setColor(cc.c3b(236,198,88))
    self.m_levelNode:addChild(levelLabel) 

    local isUseClassicPic = string.isNilOrEmpty(self.m_skinId) == true
    local pic = HeroManager.getHeroHeadPicName(self.m_itemId, self.m_skinId, isUseClassicPic)
    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 80, true)
    self.m_headPicNode:addChild(spr)
end

return MailHeroInfoCell