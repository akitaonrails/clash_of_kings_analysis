
local superClass = Drequire("game.TheHeavens.TheHeavensMainView")
local TheHeavensDiscoveryView = class("TheHeavensDiscoveryView", superClass)

local LabelSmoker = require("Editor.LabelSmoker")
local MarqueeSmoker = require("Editor.MarqueeSmoker")

function TheHeavensDiscoveryView:create(toView, lastInfoData)
	return superClass:create(toView, lastInfoData)
end

function TheHeavensDiscoveryView:initView()
	superClass.initView(self)

	self.ui.m_nodeProcess:setVisible(false)
	self.ui.m_discoveryRoot:setVisible(true)
	self.ui.m_layerReward:setVisible(true)

	self.ui.m_titleBg:setVisible(false)
	self.ui.m_selectLight:setPositionX(431 + 7)

	LabelSmoker:setText(self.ui.m_lbbaozhang, "683839")
	LabelSmoker:setText(self.ui.m_lbbaozhangdesc, "683840")
	LabelSmoker:setText(self.ui.m_tanshuo, "670090")

	LabelSmoker:setText(self.ui.m_lbUp, "670476")
	LabelSmoker:setText(self.ui.m_tansuo, "670090")
	MarqueeSmoker:setText(self.ui.m_lblChooseHeroDes, "683841")
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, getLang('102148'))

	self:addSpine()

	return true
end

function TheHeavensDiscoveryView:onEnter()
	superClass.onEnter(self)
	UIComponent:call('hideReturnBtn')

end

function TheHeavensDiscoveryView:updateView(params)
	local tbl = superClass.updateView(self, params)


	-- local showLevelData = clone(self.levelData)
	-- table.sort( showLevelData, function (a, b)
	-- 	return atoi(a.level) > atoi(b.level)
	-- end )
	
	-- self.ui:setTableViewDataSource("m_listTableView1", showLevelData)

	self.ui.m_lblBuffHeroDes1:setVisible(false)
	self.ui.m_lblBuffHeroDes2:setVisible(false)

	-- self.ui.m_btnStartExplore:setVisible(true)
	-- self.ui.m_btnGetReward:setVisible(true)

	self.ui.m_lblMonthCardDes1:setVisible(false)
	self.ui.m_lblMonthCardDes2:setVisible(false)
	local haveCard = self.thCtrl:getWeekCardLeftDay() > 0
	self.ui.m_btnBuy:setVisible(not haveCard)
	self.ui.m_cardlefttime:setVisible(haveCard)
	self.ui.m_nodeMCard:setVisible(self.thCtrl:isUIV2NewOpen())

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuyMonthCard, "")
	
	local timeNow = utils.timeNow() * 1000
	local tEndtime = tonumber( tbl.weekCardEndTime or (timeNow))
	local timeDuration = math.floor((tEndtime - timeNow) / 1000)

	if timeDuration>0 then
		utils.attachCDForLabel( self.ui.m_cardlefttime, timeDuration, {{func=function (  )
			-- self.ui.m_cardSp:setVisible(false)
			-- self.ui.m_cardlefttime:setVisible(false)
		end}})
	end
	utils.attachBgToLabel(self.ui.m_lbUp, "technology_11.png")
	utils.attachBgToLabel(self.ui.m_tansuo, "technology_11.png")

	self.m_rewardTableView:setScale(0.9)
end

local TheHeavensRewardCellSuper = Drequire("game.TheHeavens.TheHeavensRewardCell")
local TheHeavensRewardCell = class('TheHeavensRewardCellV2', TheHeavensRewardCellSuper)

function TheHeavensRewardCell:create(data, idx)
    local ret = TheHeavensRewardCell.new()
	Drequire("game.TheHeavens.TheHeavensRewardCell_ui"):create(ret)
	if ret:initView(data, idx) then
		return ret
    end
    return nil
end

function TheHeavensRewardCell:setData(info, idx, iconSize)
	TheHeavensRewardCellSuper.setData(self, info, idx, iconSize)

	self.ui.m_lockSpr:setVisible(self.ui.m_lblName:isVisible())
end

function TheHeavensRewardCell:initView(data, idx)
	TheHeavensRewardCellSuper.initView(self, data, idx)
	self.ui.m_lblName:setContentSize(cc.size(60, 20))
	-- self.ui.m_sprPlus:setSpriteFrame(utils.getSafeSpriteFrame("ICON_suo01.png", "blankFrame.png"))
	-- self.ui.m_lblName:setColor(cc.BLACK)
	return true
end


-- 奖励
function TheHeavensDiscoveryView:gridAtIndex(tab, idx)
	if (idx >= #self.m_rewardData) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_rewardData[idx + 1]

	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(data, idx, 65) end
	else
	 	local node = TheHeavensRewardCell:create(data, idx, 65)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end

	return cell
end

function TheHeavensDiscoveryView:gridSizeForTable(tab)
	return 75, 75
end

function TheHeavensDiscoveryView:addHeroAndDragon(info, parent)
	local ch_arr = info
	local dx = 16
	local to_edge = 16

	if #ch_arr > 1 then
		ch_arr[1].pos.x = ch_arr[1].pos.x + to_edge
		ch_arr[#ch_arr].pos.x = ch_arr[#ch_arr].pos.x - to_edge

		for i, v in ipairs(ch_arr) do
			if i > 1 and i < #ch_arr then
				ch_arr[i].pos.x = ch_arr[i].pos.x - dx * (i - 2)
			end
		end
	end

	superClass.addHeroAndDragon(self, info, parent)
end

function TheHeavensDiscoveryView:onSwitch1(pSender, event)
	PopupViewController:call("removePopupView", self)
	local view = Drequire("game.TheHeavens.TheHeavensLevelUpView"):create("levelup", self.m_lastInfoData)
    PopupViewController:addPopupInView(view)
end

function TheHeavensDiscoveryView:onSwitch2(pSender, event)
end

function TheHeavensDiscoveryView:handleStartExplore()
	local params = {heroId=self.chooseHeadId, dragonId=self.chooseDragonId, reward=self.thCtrl.chooseRw}
		self.thCtrl:requestStartExpore(params)
end

function TheHeavensDiscoveryView:updateChooseHeroAndDragon()
	for _, v in ipairs(self.chooseHeroAndDragon) do
		if v.headId ~= "0" then 
			if v.type == 0 then
				v.value = 0
				local idx = table.findVar(self.thCtrl.luckyConfig.luckyHeros, v.headId)
				if idx then
					local heroInfo = HeroManager.getHeroInfoById(v.headId)
					v.level, v.value = self.thCtrl:getExploreLvAndValue(v.headId, heroInfo.level, true)
					-- 英雄加成，月卡加成
					self.thCtrl.addItemBuff = 1 + atoi(v.value) + CCCommonUtilsForLua:call("getStateEffectValueByNum", 5971)/100
				else
					self.thCtrl.addItemBuff = 1 + CCCommonUtilsForLua:call("getStateEffectValueByNum", 5971)/100
				end
			else
				v.value = 0
				if v.headId == self.thCtrl.luckyConfig.luckyDragon then
					local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", v.headId)
					v.level, v.value = self.thCtrl:getExploreLvAndValue(v.headId, dragonInfo:call("getLevel"), true)
				end
			end
		else
			-- TODO: headId == 0 
		end
	end
	self:updateBuffLable()
end

-- 获取引导结点
function TheHeavensDiscoveryView:getGuideNode( key )
	if key == 'LUA_THD_reward' then
		return nil
	elseif key == 'LUA_THD_explore' then
		return self.ui.m_btnStartExplore
	elseif key == 'LUA_THD_refresh' then
		return self.ui.m_btnRefresh
	elseif key == 'LUA_THD_get' then
		return self.ui.m_btnGetReward
	elseif key == 'AC_back' then
		return self.ui.m_popupReturnBtn
	end
end

return TheHeavensDiscoveryView