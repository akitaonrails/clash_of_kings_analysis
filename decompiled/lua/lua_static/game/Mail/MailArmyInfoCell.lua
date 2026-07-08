local MailArmyInfoCell = class("MailArmyInfoCell", function()
    return cc.Layer:create()
end)

MailArmyInfoCell.__index = MailArmyInfoCell
-----------------------------------------------------------------------------------------
local MailArmyInfoIcon = class("MailArmyInfoIcon", function()
    return cc.Node:create()
end)

MailArmyInfoIcon.__index = MailArmyInfoIcon

function MailArmyInfoIcon:create(param)
    local ret = MailArmyInfoIcon.new()
    if ret:init(param) == false then
        return nil
    end
    return ret
end

function MailArmyInfoIcon:init(param)
    CCLoadSprite:call("doResourceByCommonIndex", 200, true)
    CCLoadSprite:call("doResourceByCommonIndex", 202, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)

    self.m_icon = param.icon
    self.m_size = param.size
    self.m_star = param.star
    self.m_grey = param.grey

    local spr = CCLoadSprite:call("createSprite", self.m_icon)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, self.m_size, true)
    if self.m_grey then
        CCCommonUtilsForLua:call("setSpriteGray", spr, true)
    end
    self:addChild(spr)

    local starSpr = CCLoadSprite:call("createSprite", "soldier_star_lv.png")
    starSpr:setPosition(cc.p(self.m_size * 5 / 16, self.m_size * 3 / 8))
    starSpr:setScale(0.8)
    if self.m_grey then
        CCCommonUtilsForLua:call("setSpriteGray", starSpr, true)
    end
    self:addChild(starSpr)

    local labelBm = CCLabelIFBMFont:call("create3", tostring(self.m_star), "pve_fnt_boss.fnt")
    if labelBm then
        labelBm:call("setFontSize", 8)
        tolua.cast(labelBm, "cc.Node"):setPosition(starSpr:getPosition())
        self:addChild(tolua.cast(labelBm, "cc.Node"))
        if self.m_star < 1 then
            starSpr:setVisible(false)
            tolua.cast(labelBm, "cc.Node"):setVisible(false)
        end
    end

    return true
end
-----------------------------------------------------------------------------------------

function MailArmyInfoCell:create(param)
    local ret = MailArmyInfoCell.new()
    if ret:init(param) == false then
    	return nil
    end
    return ret
end

function MailArmyInfoCell:init(param)
	--初始化界面
	MyPrint("MailArmyInfoCell init start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/NEW_MailArmyInfoCell.ccbi"

  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("MailArmyInfoCell loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
	self:addChild(nodeccb)

	self.m_armId = param.armId --士兵配置id
    self.m_num = param.num -- 士兵数量
    self.m_starLevel = param.starLevel --士兵星级
    self.m_isAbout= param.isAbout -- 是否显示大概值
    self.m_race = param.race

    -- self.m_nameText:setBMFontFilePath("Arial_Bold_Regular.fnt");
    -- self.m_numText:setBMFontFilePath("Arial_Bold_Regular.fnt");

	self:refreshView()

	return true
end

function MailArmyInfoCell:refreshView()
    local numStr = ""
    if self.m_num >= 0 then
        if self.m_isAbout then
            numStr = "~"
        end

        numStr = numStr..CC_CMDITOA(self.m_num)
    end
    self.m_numText:setString(numStr)

    local icon = ArmyController:call("getArmyIconById", tostring(self.m_armId), self.m_race)
    MyPrint("MailArmyInfoCell:fubin icon "..icon)
    local pic = SoldierIconCell:call("create", icon, 110, self.m_armId, true, self.m_starLevel)
    if nil ~= pic then
        self.m_headPicNode:addChild(pic)
    else
        local iconNode = MailArmyInfoIcon:create({icon = icon, size = 110, star = self.m_starLevel, grey = false})
        self.m_headPicNode:addChild(iconNode)
    end

    local num1 = CCCommonUtilsForLua:call("getPropById", self.m_armId, "level")
    local lvSpr = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))
    self.m_levelNode:addChild(lvSpr)
    -- CCCommonUtilsForLua:call("setSpriteMaxSize", lvSpr, 90, true)
    local armyName = ArmyController:call("getArmyNameById", tostring(self.m_armId), self.m_race)
    MyPrint("MailArmyInfoCell:fubin armyName "..armyName)
    self.m_nameText:setString(armyName)
end

return MailArmyInfoCell
