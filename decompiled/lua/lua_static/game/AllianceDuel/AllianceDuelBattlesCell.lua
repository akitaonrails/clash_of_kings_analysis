local AllianceDuelBattlesCell = class("AllianceDuelBattlesCell", function()
    return cc.Layer:create()
end)

function AllianceDuelBattlesCell:create(idx)
    local cell = AllianceDuelBattlesCell.new()
    Drequire("game.AllianceDuel.AllianceDuelBattlesCell_ui"):create(cell, 0)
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

function AllianceDuelBattlesCell:refreshCell(info, idx)
    self.info = info
    self.isInBattle = (info.round == self.adCtrl.m_curRound)
    self.ui.m_bg1:setVisible(not self.isInBattle)
    self.ui.m_bg2:setVisible(self.isInBattle)
    self.ui.m_upLine1:setVisible(not self.isInBattle)
    self.ui.m_upLine2:setVisible(self.isInBattle)
    self.ui.m_downLine1:setVisible(not self.isInBattle)
    self.ui.m_downLine2:setVisible(self.isInBattle)
    if self.isInBattle then
        self.ui.m_lblDes:setColor(cc.c3b(254,109,109))
    else
        self.ui.m_lblDes:setColor(cc.c3b(236,220,170))
    end

    local txtTbl = {"624023", "624024", "624025"}--战报
    if self.info.showType == 1 then --视频
        txtTbl = {"624067", "624068", "624069"}
    end
    self.ui.m_lblReportTitle:setString(getLang(txtTbl[idx+1]))
    
    self:setResutlInfo(info)
    self:setAllianceFlagAndName(info)
end

function AllianceDuelBattlesCell:setAllianceFlagAndName(info)
	local flag1 = AllianceFlagPar:call("create", info.leftIcon .. ".png")
	flag1 = tolua.cast(flag1, "cc.Node")
	flag1:setScale(150/flag1:getContentSize().width)
	self.ui.m_headNode1:addChild(flag1)
	self.ui.m_lblName1:setString(info.leftName)

	local flag2 = AllianceFlagPar:call("create", info.rightIcon .. ".png")
	flag2 = tolua.cast(flag2, "cc.Node")
	flag2:setScale(150/flag2:getContentSize().width)
	self.ui.m_headNode2:addChild(flag2)
	self.ui.m_lblName2:setString(info.rightName)
end

function AllianceDuelBattlesCell:setResutlInfo(info)
    if info.round > 0 then
        local str = ""
        if info.lnum == 1 then 
            str = "623939"
        else
            str = "623940"
        end
        if self.isInBattle then
            str = "624026"
        end
        self.ui.m_lblDes:setString(getLang(str))
    else
        self.ui.m_lblDes:setString(getLang("624027"))
    end
end

function AllianceDuelBattlesCell:onEnter()
	
end

function AllianceDuelBattlesCell:onExit()
	
end

function AllianceDuelBattlesCell:onTouchBegan(x, y)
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

function AllianceDuelBattlesCell:onTouchMoved(x, y)
end

function AllianceDuelBattlesCell:onTouchEnded(x, y)
    self:setScale(1)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_bg1, x, y) then
        if self.info.round > 0 then
            if self.isInBattle == false then -- 不是当前战斗round可以看所有战报
                self.info.st = -1
            end
            if self.info.showType == 1 then --视频
                local params = {
                	period = self.adCtrl.m_battlePeriod.playBack,
                	round = self.info.round
                }
                self.adCtrl:requestData(self.adCtrl:getMsgStr("view"), params)
            else -- 战报
                local view = Drequire("game.AllianceDuel.AllianceDuelReportListView"):create(self.info)
                PopupViewController:addPopupInView(view)
            end
        end
    end
end

return AllianceDuelBattlesCell