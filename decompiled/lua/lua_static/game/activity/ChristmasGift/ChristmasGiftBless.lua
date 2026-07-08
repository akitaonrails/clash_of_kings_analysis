-- @Author:fenghaibin 
-- @Date: 2020-11-20
-- @Description: 圣诞赠礼 许愿页
local ChristmasGiftBless = class("ChristmasGiftBless", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function ChristmasGiftBless:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"ChristmasGiftBless.ccbi",0,viewSize,true,
    {'onBtnChoose','onBtnShare','onBtnGoto','onGetAggBtn'})
    self:initView(params)
end

function ChristmasGiftBless:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.ChristmasGift.ChristmasGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ChristmasGiftBless:initView(params)
    if table.isNilOrEmpty(params) then
        return
    end
    self.m_data = params.data
    self.actId = self:getMgrIns():getActId()
    self.shareId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
    -- self.shareId = '30005118'
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnChoose, getLang("9461538"))  --9461538=选择
    self.ui.m_chooseGiftTxt:setString(getLang('9461539'))   --9461537=选择一种道具，向圣诞老人许下愿望！
    self.ui.m_christBless:setString(getLang('9461542')) --9461542=我的圣诞心语：
    self.ui.m_blessItem:setString(getLang('9461543'))    -- 9461543=许愿物品
    self.ui.m_getBlessCoutDes:setString(getLang('9461545')) -- 9461545=获取心愿值：
    self.ui.m_shareDes:setString(getLang('9461546') .. '+'.. params.data.shareScore)    -- 9461546=每日首次分享心愿
    self.ui.m_gotoDes:setString(getLang('9461547') .. '+' .. params.data.showScore)     -- 9461547=每日首次查看他人心愿
    self.ui.m_bottomTxt:setString(getLang('9461550'))   -- 9461550=12月25日即可领取心愿物品，领取数量为心愿值/10
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnShare, getLang("9461548"))  -- 9461548=分享
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGoto, getLang("9461549"))  -- 9461549=前往

    self:initTableView()
    -- self:initAnimAndParNode()
    self.m_selectEvent = utils.getEventClass():new()
    self.m_selectEvent:add(self.refreshSelect,self)
    self:getMgrIns():getReBlessViewEvent():add(self.updateView,self)
    self:getMgrIns():getReBlessTxtEvent():add(self.refreshTxt,self)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:refreshTxt(params.data)
end

function ChristmasGiftBless:refreshTxt(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    self:updateView(data)
    PopupViewController:call("removeLevel4PopupView")
    local vow_tbl = {}
    local commit_tbl = {}
    local special_tbl = {}
    local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    if not table.isNilOrEmpty(data.vowArray) then
        local rwdTxt = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
        local tAggRwdTxt = {}
        local rwdTxtTbl = string.split(rwdTxt,';')
        for k,v in ipairs(rwdTxtTbl) do
            table.insert(tAggRwdTxt, getLang(v))
        end

        for k,v in ipairs(data.vowArray) do
            local tmpData = {}
            local commitStr = getLang('9461551',v.name) .. v.vow
            if v.uid == uid then
                table.insert(special_tbl, commitStr)
            end
            table.insert(commit_tbl, commitStr)
            table.insert(tmpData, commitStr)
            table.insert(tmpData, v)
            table.insert(vow_tbl, tmpData)
        end
        local callback = function(str)
            if table.findVar(tAggRwdTxt, str) then
                local view = Drequire("game.activity.ChristmasGift.ChristmasGiftGetAgg"):create()
                PopupViewController:addPopupView(view)
                return
            end
            local vowData = table.find(vow_tbl, function(cur)
                return cur[1] == str
            end)
            if not table.isNilOrEmpty(vowData) then
                local params = {}
                params.title = vowData[2].name
                params.info = vowData[2].vow
                params.data = self.m_data
                local view = Drequire("game.activity.ChristmasGift.ChristmasGiftChoose"):create(params)
                PopupViewController:addPopupView(view)
            end
        end
        local config = {
            callback = callback,
            special_tbl = special_tbl,
            special_color = cc.c3b(66, 255, 0),
        }
        -- 可领取彩蛋
        if data.agg == '0' 
        and not string.isNilOrEmpty(rwdTxt)
        and not string.isNilOrEmpty(data.userVow) then
            config.reward_txt_tbl = tAggRwdTxt
            config.reward_color = cc.c3b(255, 25, 25)
            config.reward_min_interval = 5
            config.reward_max_interval = 10
            config.reward_bg = '7anniversary_009.png'
        end
        local viewsize = self.ui.m_commitNode:getContentSize()
        local commitView = Drequire('utils.commonBulletScreen'):create(viewsize, commit_tbl, config)
        self.ui.m_commitNode:removeAllChildren()
        self.ui.m_commitNode:addChild(commitView)
    end
end

function ChristmasGiftBless:onSwitchChanged( isSelect )
    if isSelect and self.m_data then
        self:refreshTxt(self.m_data)
    else
        self.ui.m_commitNode:removeAllChildren()
    end
end

function ChristmasGiftBless:updateView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    self.ui.m_aggNode:setVisible(false)
    self.m_allyAggParam = self:getMgrIns():getAllyAggParam()
    local noBless = string.isNilOrEmpty(data.userVow)
    self.ui.m_nodeDown1:setVisible(noBless)
    self.ui.m_nodeDown2:setVisible(not noBless)
    if noBless then
        self.selectIdx = -1
        local function callback(idx)
            return self.selectIdx == tonumber(idx)
        end
        local tblData = string.split(data.itemStr, ';')
        local cellListData = {}
        for k,v in ipairs(tblData) do
            local cellData = {}
            cellData.itemData = {
                itemId = v,
                itemNum = '1',
            }
            cellData.selectEvent = self.m_selectEvent
            cellData.selectCb = callback
            table.insert(cellListData, cellData)
        end
        self.m_cellListData = cellListData
        self:setTableViewDataSource("m_contentTable", cellListData)
    else
        self.ui.m_blessTxt:setString(data.userVow)
        self.ui.m_blessCount:setString(getLang('9461544')..data.score)   -- 9461544=心愿值：
        local params = {
            itemId = data.itemId,
            itemNum = '1',
        }
        local goods_icon = utils.makeGoodsIcon(params.itemId,params.itemNum,nil,{"icon_kuang.png",
        70,1,{cc.c3b(255, 255, 255),20} })
        self.ui.m_iconNode:removeAllChildren()
        self.ui.m_iconNode:addChild(goods_icon)
    end
end

--特殊特效动画在这里添加
function ChristmasGiftBless:initAnimAndParNode()
	local animaObj = utils.createSpine( 'ChristmasGiftBless_face', 'animation' )
    if animaObj then
        self.ui.m_bgAnim:removeAllChildren()
		self.ui.m_bgAnim:addChild(animaObj)
	end
end

function ChristmasGiftBless:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.ChristmasGift.ChristmasGiftBlessCell", 
		cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 
        6, "ChristmasGiftBlessCell")
end

function ChristmasGiftBless:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function ChristmasGiftBless:onCleanup()
    self.m_selectEvent:remove(self.refreshSelect,self)
    self:getMgrIns():getReBlessViewEvent():remove(self.updateView,self)
    self:getMgrIns():getReBlessTxtEvent():remove(self.refreshTxt,self)
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function ChristmasGiftBless:refreshSelect(tbl)
    self.selectIdx = tonumber(tbl.index)
end

function ChristmasGiftBless:onBtnChoose()
    if self.selectIdx < 0 then
        CCCommonUtilsForLua:call("flyHint", "", "",getLang('350038'))  --350038=未选择
        return
    end
    local params = self.m_cellListData[self.selectIdx+1].itemData
    local view = Drequire("game.activity.ChristmasGift.ChristmasGiftInputView"):create(params)
    PopupViewController:addPopupView(view)
end

function ChristmasGiftBless:onBtnShare()
	local function callback(tblData)
        local function delay_req()
            if self.m_data.isShare == '0' then
                self:getMgrIns():reqScore('0')
            end
		end
		if tblData.shareResult == 1 then
			performWithDelay(self,delay_req,0.5)
		end
	end
	local view = Drequire("game.CommonPopup.CommonShareView"):create(1, self.shareId, nil, callback, "ChristmasGiftBless")
	if view and view:hasAnyShareChannel() then
		PopupViewController:addPopupView(view)
	end
end

function ChristmasGiftBless:onBtnGoto()
    if table.isNilOrEmpty(self.m_data.vowArray) then
        return
    end
    local params = {}
    local idx = math.random(1, #self.m_data.vowArray)
    params.title = self.m_data.vowArray[idx].name
    params.info = self.m_data.vowArray[idx].vow
    params.data = self.m_data
    local view = Drequire("game.activity.ChristmasGift.ChristmasGiftChoose"):create(params)
    PopupViewController:addPopupView(view)
end

function ChristmasGiftBless:update(dt)
    if not self.m_data then
        return
    end
    if not table.isNilOrEmpty(self.m_allyAggParam) 
    and self.m_data.isRewardAgg == '0' 
    and not string.isNilOrEmpty(self.m_data.userVow) then
        local lastTime = 0
        local nowtime = getTimeStamp()
        local aggEndTime = tonumber(self.m_allyAggParam.endTime) / 1000
        if aggEndTime > nowtime then
            self.ui.m_aggNode:setVisible(true)
            lastTime = format_time(aggEndTime - nowtime)
            self.ui.m_timeLabel:setString(lastTime)
        else
            self.ui.m_aggNode:setVisible(false)
            self:getMgrIns():clearAllyAggParam()
        end
    end
end

function ChristmasGiftBless:onGetAggBtn()
    local uuid = self.m_allyAggParam.uuid
    self:getMgrIns():reqRewardAgg(uuid)
end

return ChristmasGiftBless