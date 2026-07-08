-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-10 11:12:39
local superClass = Drequire("game.activity.GoldBasin.GoldBasinNafu")
local BlackFriday2019Nafu = class("BlackFriday2019Nafu", superClass)


function BlackFriday2019Nafu:create(data,mgrIns)
    local view = BlackFriday2019Nafu.new()
    local basinMgrIns = require("game.activity.BlackFriday2019.BlackFriday2019Mgr").getInstance():getBasinMgrIns()
    Drequire("game.activity.GoldBasin.GoldBasinNafu_ui"):create(view, 0)
    if view:initView(data,basinMgrIns) then

    	view:handleBg()
    	return view 
    end
end

function BlackFriday2019Nafu:setBasinBg(  )
	local sf = utils.getSafeSpriteFrame("b5_2019_06.png","blankFrame.png")
	self.ui.m_topBg:setSpriteFrame(sf)
end

function BlackFriday2019Nafu:handleBg(  )
	self:setBasinBg()
	self.ui.m_topBg:setPositionY(self.ui.m_topBg:getPositionY() - 90)
	self.ui.m_topBg:setOpacity(255)

	self.ui.m_coinBg1:setVisible(false)
	self.ui.m_recordButton:setVisible(false)
	self.ui.m_helpBtn:setVisible(false)

	self.ui.m_nafuDesc:setString(getLang("350404"))
end

function BlackFriday2019Nafu:onPrayResp( resp )
	if resp then
		self:refreshTicket()
		if resp.nextFreeTime then
			self.m_freeComp:setTimeStamp(tonumber( resp.nextFreeTime) / 1000)
			-- self:setFreeButton(tonumber( resp.nextFreeTime) / 1000)
		end

		---- utils.dump(resp,"GoldBasinNafu:onPrayResp,,,")
		if resp.m_prayFrom == "nafu" and not table.isNilOrEmpty(resp.itemArray) then

		 	self.dataController:showNaFuCongra(resp)
		end


		if not string.isNilOrEmpty(resp.allServerGold) then
			self:refreshGoldInBasin(resp.allServerGold)
		end

		if not string.isNilOrEmpty(resp.newProcess) then
			self:refreshBox()
		end
	end
end

function BlackFriday2019Nafu:prepareData( data )
	local res = {}
	if not table.isNilOrEmpty(data.goodsArray) then
		local total = 0
		for i,v in ipairs(data.goodsArray) do
			total = total + tonumber(v.power)
		end

		
		for i,v in ipairs(data.goodsArray) do
			table.insert(res,string.format("%.4f",tonumber(v.power) / total * 100))
		end
	end

	return res
end

function BlackFriday2019Nafu:getRateData( data )
	local rate_data = self.m_rateData
	if not rate_data then
		rate_data = {titleName=getLang("102139"),btnName=getLang("101274"),rewardId=""}
		local reward = {}
		rate_data.reward = reward
		local rate_r = self:prepareData(data)
		for i,v in ipairs(data.goodsArray) do
			local t = {type='7',value={id=v.goodsId,num=v.goodsNum,rate=rate_r[i]}}
			table.insert(reward,t)
		end
		self.m_rateData = rate_data
	end
	return rate_data
end

function BlackFriday2019Nafu:onPreviewClick(pSender, event)
	local view = Drequire("commonView.RewardListShowView"):create(self:getRateData(self.m_data))
	PopupViewController:addPopupView(view)
end

function BlackFriday2019Nafu:setAllServerGold( data )
end

function BlackFriday2019Nafu:getBasinKey(  )
	return "basinv2"
end

function BlackFriday2019Nafu:onClickCehckBox2(pSender, event)
	local prev_state = self.m_nowCheckState
	local next_state = not prev_state
	self.m_nowCheckState = next_state
	utils.accessLocal(self.m_basinKey,next_state and '1' or '0')
	self.ui.m_checkBox2:setVisible(next_state)
	require("game.flyHint.PushNoticeMgr").getInstance():setNoticeState("350427",not next_state)
	if not self.m_setShareLab then
		self.m_setShareLab = true
		self.ui.m_shareLab2:setString(getLang("176940"))
	end
end

return BlackFriday2019Nafu