local FestivalActivitiesRecruitmentNode = class("FestivalActivitiesRecruitmentNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentNode_v2_ui"
end
function FestivalActivitiesRecruitmentNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:updateUI()
	self:reqData()
end

function FestivalActivitiesRecruitmentNode:create(actId, ccb_ui)
	local node = FestivalActivitiesRecruitmentNode.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesRecruitmentNode:initNode()
	dump("override me")
	return true
end

function FestivalActivitiesRecruitmentNode:initBase()
	self.recruitmentCtl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()
	 -- 美元道具
	self.itemId = ToNewServerController.getInstance().itemId

	local isPad = CCCommonUtilsForLua:isIosAndroidPad()
	LibaoCommonFunc.createDataItemTouchNode(
		{
			itemData = {
							type = 0,
							itemId = atoi(self.itemId),
							desScale = isPad and 1.8 or 1,
						},
			iconNode = self.ui.m_picNode,
			iconSize = 50,
			beTouch = true,
		}
	)
	self.ui.m_picNode:removeChildByTag(GOODS_BG_TAG)
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_exchangeBtn, getLang("4249891")) -- 4249891=兑换礼包
end

function FestivalActivitiesRecruitmentNode:onEnter()
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
	self.ui.m_listTableView:setTouchEnabled(false)
	self.ui.m_listTableView:setTouchEnabled(true)
	self:refreshItem()
end

function FestivalActivitiesRecruitmentNode:refreshItem()
	local tInfo = ToolController:call("getToolInfoByIdForLua", atoi(self.itemId))
	if tInfo then
		local cnt = tInfo:call("getCNT")
		self.ui.m_itemNumLabel:setString(CC_CMDITOA(cnt))
	end
end

function FestivalActivitiesRecruitmentNode:updateUI()
	
	local data = self.recruitmentCtl:getData(self.actId)
	dump(data, "FestivalActivitiesRecruitmentNode:updateUI~~~~")
	if not data then return end
	--test
	-- data.luckyReturnType = 1
	-- data.hasBind = true
	-- 初始化
	local listSize = self.ui.m_listNode:getContentSize()
	self.listWidth = listSize.width
	local positionY = 0
	if data.luckyReturnType == 1 then -- 回归玩家
		self.ui.m_exchangeNode:setVisible(false)
		listSize.height = listSize.height + 50
		positionY = positionY - 50
		if data.hasBind then
			self.ui.m_contectNode:setVisible(true)
		else
			self.ui.m_contectNode:setVisible(false)
		end
	else -- 非回归玩家
		self.ui.m_exchangeNode:setVisible(true)
	end
	self.ui.m_listTableView:setContentSize(listSize)
	self.ui.m_listTableView:setPositionY(positionY)
	Drequire("Editor.TableViewSmoker"):createView(self.ui, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRecruitmentTableCell", 1, 10, "FestivalActivitiesRecruitmentTableCell")

	-- 添加内容
	self.m_data = {}
	if data.luckyReturnType == 1 then -- 回归玩家
		-- 礼包
		table.insert(self.m_data, {
			mType = "Btn",
			mInfo = {
				activityId = self.actId,
			},
			parent = self.ui.m_listTableView
		})
		-- 激活码
		table.insert(self.m_data, {
			mType = "Item",
			mInfo = {
				activityId = self.actId,
				luckyReturnType = data.luckyReturnType,
				hasBind = data.hasBind,
				code = data.code,
				friendServerId = data.friendServerId,
				friendName = data.friendName,
			},
			parent = self.ui.m_listTableView,
		})
		if not data.hasBind then
			table.insert(self.m_data, {
				mType = "NextReward",
				mInfo = {
					activityId = self.actId,
					awardId = data.returnAwardId,
					luckyReturnType = 1,
				},
				parent = self.ui.m_listTableView,
			})

		end
	else -- 非回归玩家
		-- 激活码
		table.insert(self.m_data, {
			mType = "Item",
			mInfo = {
				activityId = self.actId,
				luckyReturnType = data.luckyReturnType,
				hasBind = data.hasBind,
				code = data.code,
				friendServerId = data.friendServerId,
				friendName = data.friendName,
			},
			parent = self.ui.m_listTableView,
		})
		if self.recruitmentCtl:isNewRecruit(self.actId) then 
			--已招募玩家
			-- if #data.callbackPlayerArray > 0 then
				for i = 1, #data.callbackPlayerArray do
					table.insert(self.m_data, {
						mType = "Player",
						mInfo = {
							activityId = self.actId,
							info = data.callbackPlayerArray[i]
						},
						parent = self.ui.m_listTableView,
					})
				end

				if data.rewardArray and #data.rewardArray > 0 then
					for i=1, #data.rewardArray do
						table.insert(self.m_data, {
							mType = "NextReward",	
							mInfo = {
								activityId = self.actId,
								nextCount = data.rewardArray[i].bindNum or "",
								mbLimit = data.rewardArray[i].mbLevelLimitStr or "",
								awardId = data.rewardArray[i].rewardIdStr or "",
								luckyReturnType = 0,
								newReward = true,
							},
							parent = self.ui.m_listTableView,
						})
					end
				elseif data.awardArray and #data.awardArray > 0 then
					for i=1, #data.awardArray do
						table.insert(self.m_data, {
							mType = "NextReward",	
							mInfo = {
								activityId = self.actId,
								nextCount = data.awardArray[i].num,
								awardId = data.awardArray[i].awardId,
								luckyReturnType = 0,
							},
							parent = self.ui.m_listTableView,
						})
					end
				end
			-- else
			-- 	table.insert(self.m_data, {
			-- 		mType = "Btn",
			-- 		parent = self.ui.m_listTableView,
			-- 	})
			-- end
			
		else
			-- 任务
			for i = 1, #data.callbackTaskArray do
				table.insert(self.m_data, {
					mType = "Cell",
					mInfo = {
						activityId = self.actId,
						info = data.callbackTaskArray[i]
					},
					parent = self.ui.m_listTableView,
				})
			end
		end
		dump(self.m_data, "qwedffdsfewrewr")

	end

	-- 设置 TableView 数据
	self.ui:setTableViewDataSource("m_listTableView", self.m_data)
end

function FestivalActivitiesRecruitmentNode:cellSizeForTable(tab, idx)
	if self.m_data[idx + 1].mType == "Btn" then
		if not self.m_btnHeight then
			local btnNode = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentBtn"):create()
			self.m_btnHeight = btnNode:getHeight()
		end
		return self.listWidth, self.m_btnHeight
	elseif self.m_data[idx + 1].mType == "Item" then
		local data = self.recruitmentCtl:getData(self.actId)
		if not data then return self.listWidth, 0 end
		local itemNode = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentItem"):create(self.actId, data.luckyReturnType, data.hasBind, data.code, data.friendServerId, data.friendName)
		return self.listWidth, itemNode:getHeight()
	elseif self.m_data[idx + 1].mType == "Cell" then
		return self.listWidth, 140
	elseif self.m_data[idx + 1].mType == "PlayerCount" then
		return self.listWidth, 40
	elseif self.m_data[idx + 1].mType == "Player" then
		return self.listWidth, 110
	elseif self.m_data[idx + 1].mType == "NextReward" then
		return self.listWidth, 140
	end
end

function FestivalActivitiesRecruitmentNode:reqData()
	self.recruitmentCtl:reqData(self.actId)
end

function FestivalActivitiesRecruitmentNode:onClickExchangeBtn()
	Dprint("FestivalActivitiesRecruitmentNode:onClickExchangeBtn")
	local data = self.recruitmentCtl:getData(self.actId)
	if data and data.luckyReturnType ~= 1 then
		-- 非回归玩家 打开活动界面
		local view = Drequire("game.activity.toNewServer.KingReturnView"):create()
		PopupViewController:addPopupInView(view)
		CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
	end
end

function FestivalActivitiesRecruitmentNode:onClickContectBtn(  )
	local data = self.recruitmentCtl:getData(self.actId)
	MailController:call("getInstance"):call("openMailDialogViewFirst", data.friendName, data.friendUid)
end

return FestivalActivitiesRecruitmentNode
