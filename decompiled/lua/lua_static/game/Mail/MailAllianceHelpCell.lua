local MailAllianceHelpCell = class("MailAllianceHelpCell", function()
    return cc.Layer:create()
end)

MailAllianceHelpCell.__index = MailAllianceHelpCell
function MailAllianceHelpCell:create(dict)
    local ret = MailAllianceHelpCell.new()
    if ret:init(dict) == false then
    	return nil
    end
    return ret
end

function MailAllianceHelpCell:init(dict)
    self.m_dict = dict
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    self.m_node = cc.Node:create()
    self:addChild(self.m_node)
    if m_bIsPad then
        self.m_node:setScale(2.4)
        self:setContentSize(CCSize(1536, 444))
    else
    	self:setContentSize(CCSize(640, 185))
    end
	self:refreshView()
	return true
end

function MailAllianceHelpCell:refreshView()
    if self.m_dict == nil then
        return
    end

    local pic = self.m_dict:valueForKey("pic"):getCString()
    local picVer = self.m_dict:valueForKey("picVer"):intValue()
    local uid = self.m_dict:valueForKey("uid"):getCString()
    local picCircleSpr = PicCircleSprite:call("create", pic, -1, "")
    self.m_node:addChild(picCircleSpr)
    picCircleSpr:setPosition(cc.p(320, 120))

    local str = ""
    if self.m_dict:objectForKey("level") then
        local level = self.m_dict:valueForKey("level"):getCString()
        str = "Lv."..level.."  "
    end
    local nameStr = ""
    if self.m_dict:objectForKey("abbr") then
        nameStr = "("..self.m_dict:valueForKey("abbr"):getCString()..")"
    end

    nameStr = nameStr..self.m_dict:valueForKey("name"):getCString()
    str = str..nameStr
    local label = cc.Label:createWithSystemFont(str, "Helvetica", 24)
    label:setColor(cc.c3b(47, 22, 0))
    label:setString(str)
    self.m_node:addChild(label)
    label:setPosition(cc.p(320, 55))

    -- 援护所援助部队
    local infoTbl = dictToLuaTable(self.m_dict)
    if infoTbl.isShelter then
        label:setString(getLang("624832"))
        local picSpr = CCLoadSprite:call("createSprite","AT_build_shelter.png")
        picSpr:setScale(0.2)
        picCircleSpr:removeFromParent()
        picSpr:setPosition(cc.p(320, 120))
        self.m_node:addChild(picSpr)
    end

    local line = CCLoadSprite:call("createScale9Sprite", "Mail_line_02.png")
    self.m_node:addChild(line)
    line:setPreferredSize(CCSize(560, 2))
    line:setAnchorPoint(cc.p(0.5, 0.5))
    line:setPosition(cc.p(320, 25))
end

return MailAllianceHelpCell