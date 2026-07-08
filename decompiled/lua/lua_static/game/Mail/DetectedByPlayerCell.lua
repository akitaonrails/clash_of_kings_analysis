local DetectedByPlayerCell = class("DetectedByPlayerCell", function()
    return cc.Layer:create()
end)

DetectedByPlayerCell.__index = DetectedByPlayerCell
function DetectedByPlayerCell:create(mailUid, clickArea)
    local ret = DetectedByPlayerCell.new()
    if ret:init(mailUid, clickArea) == false then
    	return nil
    end
    return ret
end

function DetectedByPlayerCell:init(mailUid, clickArea)
    self.m_mailUid = mailUid
    self.m_clickArea = clickArea
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("DetectMailPopupView:init get mail info fail")
        return false
    end

	--初始化界面
	MyPrint("DetectedByPlayerCell init start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/NEW_DetectedByPlayerCell.ccbi"
    if CCCommonUtilsForLua:isIosAndroidPad() then
        ccbiURL = "hdccbi/NEW_DetectedByPlayerCell.ccbi"
    end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("DetectedByPlayerCell loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
	self:addChild(nodeccb)
    registerTouchHandler(self)
    self:setTouchEnabled(true)

	self:refreshView()
	return true
end

function DetectedByPlayerCell:refreshView()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("DetectMailPopupView:init get mail info fail")
        return
    end

    local pic = mailInfo:getProperty("pic")
    local picVer = mailInfo:getProperty("picVer")
    local uid = mailInfo:getProperty("fromUid")
    local picCircleSpr = PicCircleSprite:call("create", pic, picVer, uid)
    self.m_playHeadNode:removeAllChildren()
    self.m_playHeadNode:addChild(picCircleSpr)

    if mailInfo:getProperty("detecterName") ~= "" then
        self.m_nameText:setString(mailInfo:getProperty("detecterName"))
    else
        self.m_nameText:setString("")
        self.m_tipText:setPositionY(self.m_nameText:getPositionY())
    end

    self.m_tipText:setString(mailInfo:getProperty("contents"))
end

function DetectedByPlayerCell:onTouchBegan(x, y)
    self.m_startX = x
    self.m_startY = y
    if touchInside(self.m_headBG, x, y) and touchInside(self.m_clickArea, x , y) then
        return true
    else
        return false
    end
end

function DetectedByPlayerCell:onTouchMoved(x, y)
end

function DetectedByPlayerCell:onTouchEnded(x, y)
    if math.abs(x - self.m_startX) > 20 or math.abs(y - self.m_startY) > 20 then
        return
    end
    if touchInside(self.m_headBG, x, y) and touchInside(self.m_clickArea, x , y) then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
        if mailInfo == nil then
            MyPrint("DetectMailPopupView:init get mail info fail")
            return
        end
        if mailInfo:getProperty("fromUid") == "" or mailInfo:getProperty("fromName") then
            return
        end

        if mailInfo:getProperty("uid") == GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid") then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("RoleInfoView"), "name")
            dict:setObject(CCString:create(mailInfo:getProperty("uid")), "uid")
            LuaController:call("openPopViewInLua", dict)
        else
            local pop =PlayerInfoBtnPopUpView:call("create")
            pop:call("InitCommonBtns", mailInfo:getProperty("fromName"), mailInfo:getProperty("fromUid"))
            PopupViewController:call("addPopupView", pop, false)
        end
    end
end

return DetectedByPlayerCell