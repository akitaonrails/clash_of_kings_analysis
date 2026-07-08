local MailCommonBg = class("MailCommonBg", function()
    return cc.Layer:create()
end)

MailCommonBg.__index = MailCommonBg

function MailCommonBg:create(title, lTitle, rTitle)
    local ret = MailCommonBg.new()
    if ret:init(title, lTitle, rTitle) == false then
    	return nil
    end
    return ret
end

function MailCommonBg:init(title, lTitle, rTitle)
	--初始化界面
	MyPrint("MailCommonBg init start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/NEW_MailCommonBg.ccbi"
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    self.m_baseScale = 1.0
    self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if self.m_bIsPad then
        nodeccb:setScale(2.4)
        self.m_baseScale = 2.4
    end
	if nodeccb == nil then
		MyPrint("MailCommonBg loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
	self:addChild(nodeccb)
    self.m_title:setString(title)
    self.m_title1:setString(lTitle)
    self.m_title2:setString(rTitle)
    self.m_listBG:setVisible(false)
    self.m_totalHeigh = 0
	return true
end

function MailCommonBg:showBg()
    self.m_listBG:setVisible(true)
    self.m_listBG:setContentSize(CCSize(640, -1 * self.m_totalHeigh + self.m_titleNode:getContentSize().height))
end

function MailCommonBg:getTotalHeight()
    return (-1 * self.m_totalHeigh + self.m_titleNode:getContentSize().height) * self.m_baseScale
end

function MailCommonBg:appendChild(child, childHeight)
    if not child then
        MyPrint("MailCommonBg:appendChild child is nil")
        return
    end
    MyPrint("MailCommonBg:appendChild childHeight is "..tostring(childHeight))
    self.m_bg:addChild(child)
    self.m_totalHeigh = self.m_totalHeigh - childHeight
    child:setPosition(cc.p(0, self.m_totalHeigh))
end

return MailCommonBg