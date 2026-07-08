-- @Author: yanwei
-- @Date:   2020-06-23 17:12:03
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-10-30 16:30:08
-- 阵法出价记录
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local Utils = Drequire('game.formationTrain.utils.Utils')
local FTAuctionPriceRecordCell = class('FTAuctionPriceRecordCell', CCTableViewCell)
function FTAuctionPriceRecordCell:create( ... )
	-- body
	local view = FTAuctionPriceRecordCell.new()
	CCBLoadFile('FTAuctionPriceRecordCell', view)
	if view:initView() then
		return view
	end
end

function FTAuctionPriceRecordCell:initView( ... )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.control = FormationTrainCtr:getInstance()
    self.control:setAuctionItem(self.m_sprItem)

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.myUid = playerInfo:getProperty("uid")
	return true
end
--[[
	name 玩家名字
	price 出价金额
	time 出价时间
]]
function FTAuctionPriceRecordCell:refreshCell(info , idx)
	self.m_lblName:setString(Utils.hideName(info.name))
	--判断我自己
	local uid = info.uid
	if uid == self.myUid then
		self.m_lblName:setString(getLang('6000093'))--6000093 	我
	end
	local time = tonumber(info.time)
	local time1 = getDateTime(time,"%Y-%m-%d")
	local time2 = getDateTime(time,"%H:%M:%S")
	self.m_lblPrice:setString(info.price)
	self.m_lblTime1:setString(time1)
	self.m_lblTime2:setString(time2)

end

function FTAuctionPriceRecordCell:onEnter(  )
	
end

function FTAuctionPriceRecordCell:onExit(  )
	
end

return FTAuctionPriceRecordCell