local CiviMiracleDefenceReportCell = class("CiviMiracleDefenceReportCell",function() return CCTableViewCell:new() end)

function CiviMiracleDefenceReportCell:create()
    local cell = CiviMiracleDefenceReportCell.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceReportCell_ui"):create(cell)
    cell:init()
    return cell
end

function CiviMiracleDefenceReportCell:init()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(false)
end

function CiviMiracleDefenceReportCell:refreshCell(info,idx)
    -- dump(info,"hxq info is ")  
    self.m_info = info
    local res = atoi(info.result) == 1
    local offset_x = res and 240 or 407
    self.ui.m_txtNode:setPositionX(offset_x)
    self.ui.m_titleTxt:setString(res and getLang("115236") or getLang("115237"))
    self.ui.m_nameTxt:setString(res and GlobalDataCtr.getPlayerName() or getLang("10300050",info.round,DataController.CiviMiracleDefenceController:getMaxRound()))

    if info.mvp and info.mvp == "1" then
        self.ui.m_mvpNode:setVisible(true)
        self.ui.m_icon:setVisible(false)
    else
        self.ui.m_mvpNode:setVisible(false)
        self.ui.m_icon:setVisible(true)
    end
    self.ui.m_timeTxt:setString(CCCommonUtilsForLua:call("timeStampToHMS", atoi(info.time) / 1000))
end

function CiviMiracleDefenceReportCell:onTouchBegan(x,y)
    self.onTouch = nil
    if self.ui.m_touchLayer:isVisible() and isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = ccp(x,y)
        return true
    end
end

function CiviMiracleDefenceReportCell:onTouchMoved(x,y)
    if self.onTouch then
        if ccpDistance(self.onTouch,ccp(x,y)) > 10 then
            self.onTouch = nil
        end
    end
end

function CiviMiracleDefenceReportCell:onTouchEnded( x,y )
    if self.onTouch and ccpDistance(self.onTouch,ccp(x,y)) < 10 then        
        if self.m_info.mailUid then
            if self.m_info.mailUid == "emptymail" then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("132371"))
                self.onTouch = nil
                return
            end
            local mailInfo = MailController:call("getMailInfoByMailUid", self.m_info.mailUid)
            if mailInfo then
                MailController:call("showMailPopupFromAnroid", mailInfo)                
            else
                DataController.CiviMiracleDefenceController:sendReqServerCmd(CiviMiracleConstData.MESSAGE_TYPE[6],{uid = self.m_info.mailUid})
            end
        end        
    end
    self.onTouch = nil
end


return CiviMiracleDefenceReportCell