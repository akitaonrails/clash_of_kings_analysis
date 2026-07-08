local AllianceDuelReportListCell = class("AllianceDuelReportListCell", function()
    return cc.Layer:create()
end)

function AllianceDuelReportListCell:create(idx)
    local cell = AllianceDuelReportListCell.new()
    Drequire("game.AllianceDuel.AllianceDuelReportListCell_ui"):create(cell, 0)
    self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return cell:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return cell:onTouchMoved(x, y)  
        else  
            return cell:onTouchEnded(x, y)  
        end
    end
    cell:setTouchEnabled(true)
    cell:registerScriptTouchHandler(onTouch)
    cell:setSwallowsTouches(false)
    return cell
end

function AllianceDuelReportListCell:refreshCell(info, idx)
    self.info = info
    local ownSide = tonumber(self.info.mySide)
    self.idx = idx
    local titleStr = ""
    local infoStr = ""

    local attName = self.info.userData[1].name or ""
    local defName = self.info.userData[2].name or ""
    local data_user = {}
    self.ui.m_nodeAtt:setVisible(false)
    self.ui.m_nodeDef:setVisible(false)
    self.ui.m_sprTxtWin:setVisible(false)
    self.ui.m_sprTxtLose:setVisible(false)
    local winSide = tonumber(self.info.w_side) or 0
    local winTime = tonumber(self.info.a_win) or 0
    if ownSide == winSide then -- 己方赢了
        if ownSide == tonumber(self.info.a_side) then -- 己方攻击
            titleStr = "623953"
            -- infoStr = getLang("623957", attName, defName, attName)
            local attenuation = math.min( 100, self.adCtrl:getAttackAttenuation() * (winTime+1))
            infoStr = getLang("623977", attenuation)
            self.ui.m_nodeAtt:setVisible(true)
            self.ui.m_sprTxtWin:setVisible(true)
            table.insert( data_user, #data_user + 1, self.info.userData[1])
            table.insert( data_user, #data_user + 1, self.info.userData[2])
        else -- 己方防守
            titleStr = "623955"
            -- infoStr = getLang("623960", attName, defName, defName)
            infoStr = getLang("623980")
            self.ui.m_nodeDef:setVisible(true)
            self.ui.m_sprTxtWin:setVisible(true)
            table.insert( data_user, #data_user + 1, self.info.userData[2])
            table.insert( data_user, #data_user + 1, self.info.userData[1])
        end
    else -- 己方输了
        if ownSide == tonumber(self.info.a_side) then -- 己方攻击
            titleStr = "623954"
            -- infoStr = getLang("623958", attName, defName, defName)
            infoStr = getLang("623978")
            self.ui.m_nodeAtt:setVisible(true)
            self.ui.m_sprTxtLose:setVisible(true)
            table.insert( data_user, #data_user + 1, self.info.userData[1])
            table.insert( data_user, #data_user + 1, self.info.userData[2])
        else -- 己方防守
            titleStr = "623956"
            -- infoStr = getLang("623959", attName, defName, attName)
            local attenuation = math.min( 100, self.adCtrl:getAttackAttenuation() * (winTime+1))
            infoStr = getLang("623979", attenuation)
            self.ui.m_nodeDef:setVisible(true)
            self.ui.m_sprTxtLose:setVisible(true)
            table.insert( data_user, #data_user + 1, self.info.userData[2])
            table.insert( data_user, #data_user + 1, self.info.userData[1])
        end
    end

    -- self.ui.m_titleLabel1:setString(getLang(titleStr))
    self.ui.m_lblDes:setString(infoStr)

    for i=1, 2 do
        local userData = data_user[i]
        local head = userData.pic or "g044"
        head = head .. ".png"
        local uid = userData.uid or ""
        local picVer = userData.picVer or ""
        local picfraId = userData.picfraId or ""
        self.ui["m_headNode" .. i]:removeAllChildren()
        local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 70)
        self.ui["m_headNode" .. i]:addChild(picSpr)
        self.ui["m_lblName" .. i]:setString(userData.name)
    end
end

function AllianceDuelReportListCell:onEnter()
	
end

function AllianceDuelReportListCell:onExit()
	
end

function AllianceDuelReportListCell:onTouchBegan(x, y)
    self.m_touchPoint = cc.p(x, y)
    if (not isTouchInside(self.ui.m_bg1, x, y))then 
        return false
    end

    if (self.ui.m_bg1 and isTouchInside(self.ui.m_bg1, x, y)) then
        self:setScale(0.98)
        return true
    end
    return false
end

function AllianceDuelReportListCell:onTouchMoved(x, y)
end

function AllianceDuelReportListCell:onTouchEnded(x, y)
    self:setScale(1)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_bg1, x, y) then
        self.adCtrl:requestData(self.adCtrl:getMsgStr("readMail"), self.info.id)
    end
end

return AllianceDuelReportListCell