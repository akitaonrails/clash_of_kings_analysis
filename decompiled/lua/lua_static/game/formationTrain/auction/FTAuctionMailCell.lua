-- @Author: yanwei
-- @Date:   2020-07-10 17:38:52
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-15 10:31:15
--邮件的cell
local Utils = Drequire('game.formationTrain.utils.Utils')
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTAuctionMailCell = class('FTAuctionMailCell', CCTableViewCell)
function FTAuctionMailCell:create( tpe )
	-- body
	local view = FTAuctionMailCell.new()
	CCBLoadFile('FTAuctionMailsCell', view)
	if view:initView(tpe) then
		return view
	end
end

function FTAuctionMailCell:initView( tpe )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self:registerTouchFuncs()

    self.control = FormationTrainCtr:getInstance()
    self.configModel = self.control:getConfigModel()
    return true
end

function FTAuctionMailCell:registerTouchFuncs()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:setSwallowsTouches(false)
end

function FTAuctionMailCell:refreshCell(info , idx)
    self.mailInfo = info
    self.idx = idx

    self.m_title:setString(getLang('3000002'))--3000002=阿加莎
    local titleDialog = self.configModel:getAuctionMailTitle(info.title)
    self.m_description:setString(titleDialog)
    local cTime = tonumber(info.cTime)
    self.m_createTime:setString(Utils.getMailTime(cTime))
    
    local readed = tonumber(info.readed)--已经读取
    local rewarded = tonumber(info.rewarded)--已经领取
    if readed == 1 then
        --已读
        self.m_mailIconBg:setColor(cc.c3b(63,65,69))
        self.m_unread_Icon:setVisible(false)
        self.m_title:setPositionX(120)
    else
        self.m_mailIconBg:setColor(cc.c3b(152,57,52))
        self.m_unread_Icon:setVisible(true)
        self.m_title:setPositionX(140)
    end
    self.m_mailRewardIcon:setVisible(rewarded == 0)
end

function FTAuctionMailCell:onTouchBegan( x,y )
    self._touchBegan = false
	if isTouchInside(self.m_touchLayer, x, y) then
        self._touchBegan = true
        self._touchPosY = y
		return true
	end
	return false
end

function FTAuctionMailCell:onTouchMoved( x,y )
	-- body
    if self._touchBegan and math.abs(y-self._touchPosY)>30 then
        self._touchBegan = false
    end
end

function FTAuctionMailCell:onTouchEnded( x,y )
	if self._touchBegan and isTouchInside(self.m_touchLayer, x, y) then
		self:onTouchCell()
	end
end

function FTAuctionMailCell:onTouchCell(  )
	local view = Drequire('game.formationTrain.auction.FTAuctionMailRead'):create(self.mailInfo, self.idx+1)
	PopupViewController:addPopupView(view)
end

function FTAuctionMailCell:onRead( tbl )
    -- 读
    local info = tbl.info
    if info.uuid == self.mailInfo.uuid then
        self:refreshCell(info, self.idx)
    end
end

function FTAuctionMailCell:onReward( tbl )
    -- 领奖
    local info = tbl.info
    if info.uuid == self.mailInfo.uuid then
        self:refreshCell(info, self.idx)
    end
end

function FTAuctionMailCell:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionMailRead, self.onRead, self)
    gNotifierCenter:listen(Events.FTAuctionMailReward, self.onReward, self)
end

function FTAuctionMailCell:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionMailRead, self.onRead, self)
    gNotifierCenter:ignore(Events.FTAuctionMailReward, self.onReward, self)
end

return FTAuctionMailCell