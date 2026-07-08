local AllianceDuelTVCell = class("AllianceDuelTVCell", function()
    return cc.Layer:create()
end)

function AllianceDuelTVCell:create(idx)
    local cell = AllianceDuelTVCell.new()
    Drequire("game.AllianceDuel.AllianceDuelTVCell_ui"):create(cell, 0)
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

function AllianceDuelTVCell:refreshCell(info, idx)
    self.info = info
    -- dump(info, "AllianceDuelTVCell:refreshCell", 10)
    if self.adCtrl.m_curTvPeriod == 1 then -- 荣誉期不能点赞
        self.ui.m_lblReportTitle:setString(getLang("9710610", idx+1))
        self.ui.m_btnThumb:setEnabled(false)
    else
        self.ui.m_lblReportTitle:setString(getLang("105519"))
        if self.adCtrl:isThumbToday() then
            self.ui.m_btnThumb:setEnabled(false)
        else
            self.ui.m_btnThumb:setEnabled(true)
        end
    end
    self.ui.m_lblCommentNum:setString(info.thumb)
    self:setAllianceFlagAndName(info)
    self:setCountryFlag(info.leftCountry, 1)
    self:setCountryFlag(info.rightCountry, 2)
    
    local cf = CCLoadSprite:call("getSF", "icon_no_thumbs_up.png")
    if self.adCtrl:hasThumbReport(info.laid) then 
        cf = CCLoadSprite:call("getSF", "icon_thumbs_up.png")
    end
    if cf then
        self.ui.m_sprThumb:initWithSpriteFrame(cf)
    end
    
end

function AllianceDuelTVCell:setCountryFlag(banner, index)
    if banner == nil or banner == "" or banner == "8000" then
        banner = "UN"
    end
    banner = banner .. ".png"
    local cf = CCLoadSprite:call("getSF",banner)
    if nil ~= cf then
        self.ui["m_sprBanner" .. index]:initWithSpriteFrame(cf)
    end
end

function AllianceDuelTVCell:setAllianceFlagAndName(info)
	local flag1 = AllianceFlagPar:call("create", info.leftIcon .. ".png")
	flag1 = tolua.cast(flag1, "cc.Node")
	flag1:setScale(150/flag1:getContentSize().width)
	self.ui.m_headNode1:addChild(flag1)
	self.ui.m_lblName1:setString(string.format("(#%d)%s", info.lsid, info.leftName))

	local flag2 = AllianceFlagPar:call("create", info.rightIcon .. ".png")
	flag2 = tolua.cast(flag2, "cc.Node")
	flag2:setScale(150/flag2:getContentSize().width)
	self.ui.m_headNode2:addChild(flag2)
	self.ui.m_lblName2:setString(string.format("(#%d)%s", info.rsid, info.rightName))
end

function AllianceDuelTVCell:onEnter()
	
end

function AllianceDuelTVCell:onExit()
	
end

function AllianceDuelTVCell:onTouchBegan(x, y)
    self.m_touchPoint = cc.p(x, y)
    if (not isTouchInside(self.ui.m_bg1, x, y) or isTouchInside(self.ui.m_btnThumb, x, y))then 
        return false
    end

    if (self.ui.m_bg1 and isTouchInside(self.ui.m_bg1, x, y)) then
        self:setScale(0.98)
        return true
    end
    return false
end

function AllianceDuelTVCell:onTouchMoved(x, y)
end

function AllianceDuelTVCell:onTouchEnded(x, y)
    self:setScale(1)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_bg1, x, y) and not isTouchInside(self.ui.m_btnThumb, x, y) then
        if tonumber(self.info.round) > 0 then
            local params = {
                round = self.info.round,
                leftAid = self.info.laid,
                period = 0,
            }
            if self.adCtrl.m_curTvPeriod == 2 then -- tv
                params.period = self.adCtrl.period
            else
                params.period = self.info.period
            end
            self.adCtrl:requestData(self.adCtrl:getMsgStr("look"), params)
        end
    end
end

function AllianceDuelTVCell:onClickThumb()
    local params = {
        round = self.info.round,
        leftAid = self.info.laid,
        period = 0,
    }
    if self.adCtrl.m_curTvPeriod == 2 then -- tv
        params.period = self.adCtrl.period
    else
        params.period = self.info.period
    end
	self.adCtrl:requestData(self.adCtrl:getMsgStr("thumb"), params)
end

return AllianceDuelTVCell