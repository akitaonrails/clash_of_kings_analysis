local MailItemCell = class("MailItemCell", function()
    return cc.Layer:create()
end)

MailItemCell.__index = MailItemCell
function MailItemCell:create(title, icon, id)
    local ret = MailItemCell.new()
    if ret:init(title, icon, id) == false then
    	return nil
    end
    return ret
end

function MailItemCell:init(title, icon, id)
    self.m_title = title
    self.m_pic = icon
    self.m_id = id
    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    --初始化界面
    MyPrint("MailItemCell init start")
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/MailItemRender.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("MailItemCell loadccb error")
        return false
    end

    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)

    self:refreshView()
	return true
end

function MailItemCell:refreshView()
    self.m_nameTxt:setString(self.m_title)
    local spr = CCLoadSprite:call("createSprite", self.m_pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 85, true)
    self.m_icon:addChild(spr)
    self.m_btn:setEnabled(false)
end

function MailItemCell:clickAbilityHandle()
    return
end

return MailItemCell