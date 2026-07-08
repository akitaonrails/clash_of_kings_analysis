local MailGeneralSkillCell = class("MailGeneralSkillCell", function()
    return cc.Layer:create()
end)

MailGeneralSkillCell.__index = MailGeneralSkillCell
function MailGeneralSkillCell:create(mailUid)
    local ret = MailGeneralSkillCell.new()
    if ret:init(mailUid) == false then
    	return nil
    end
    return ret
end

function MailGeneralSkillCell:init(mailUid)
    self.m_mailUid = mailUid
    --初始化界面
    MyPrint("MailGeneralSkillCell init start")
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/NEW_MailGeneralSkillCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("DetectePlayerInfoCell loadccb error")
        return false
    end

    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)

    self:refreshView()
	return true
end

function MailGeneralSkillCell:refreshView()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        return
    end

    local pointType = mailInfo:getProperty("pointType")
    local detectReport = mailInfo:getProperty("detectReport")
    if detectReport == nil then
        return
    end

    local generalSkill = detectReport:objectForKey("generalSkill")
    if generalSkill == nil then
        return
    end

    self.m_name1:setString(getLang("128000"))
    self.m_name2:setString(getLang("128001"))
    self.m_name3:setString(getLang("128002"))
    local count1 = generalSkill:valueForKey("50000"):intValue()
    local count2 = generalSkill:valueForKey("50001"):intValue()
    local count3 = generalSkill:valueForKey("50002"):intValue()
    self.m_value1:setString(CC_CMDITOA(count1))
    self.m_value2:setString(CC_CMDITOA(count2))
    self.m_value3:setString(CC_CMDITOA(count3))
end

return MailGeneralSkillCell