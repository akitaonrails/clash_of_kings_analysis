--[[ 
    装备宝石：挖掘界面
 ]]
local EquipmentGemDigNewView = class("EquipmentGemDigNewView", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()
local EquipmentGemCommand = require("game.equipment.gem.EquipmentGemCommand")
local GEM_COL = 5
local CELL_WIDTH = 120
local CELL_HEIGHT = 100
local BOX_ITEMID = {
    36001881, --黑铁矿工宝箱
    36001880, --白银矿工宝箱
    36001879, --黄金矿工宝箱
}
---------------------------------------------------
-- 宝石单元格
local EquipmentGemDigCell = class("EquipmentGemDigCell", function() return cc.Layer:create() end )

function EquipmentGemDigCell.create(data, isFlyItem)
    local ret = EquipmentGemDigCell.new()
    ret:initView(data, isFlyItem)
    return ret
end

function EquipmentGemDigCell:initView( data, isFlyItem )
	if data == nil then
		return
	end

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/EquipmentGemDigCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end
    self:addChild(nodeccb)

    if data.itemId then
        LibaoCommonFunc.createItemInfoShow({type=0, itemId=data.itemId, num=data.rewardAdd}, self.m_nodeIcon, 80, self.m_labelName, self.m_labelName2, nil, not isFlyItem)
        self.m_labelName:setString(self.m_labelName:getString().." "..self.m_labelName2:getString())
        self.m_labelName2:setString("")
        self.m_nodeIcon:getChildByTag(GOODS_BG_TAG):setVisible(false)
        return
    end

    -- 图标
    if CCCommonUtilsForLua:isPropIdInGroup("gem", data.id) then
        if isFlyItem then
            EquipmentGemController:addGemIcon(data, self.m_nodeIcon, self.m_labelName2, nil, nil, nil, false)
        else
            EquipmentGemController:addGemIcon(data, self.m_nodeIcon, self.m_labelName)
        end
    elseif data.value then
        self.m_nodeIcon:removeAllChildren()
        CCCommonUtilsForLua:createGoodsIcon(tonumber(data.value.itemId), self.m_nodeIcon, CCSize(80, 80) )
        self.m_nodeIcon:getChildByTag(GOODS_BG_TAG):setVisible(false)
        if isFlyItem then
            self.m_labelName2:setString(CCCommonUtilsForLua:call("getNameById", data.value.itemId or data.value.id))
        else
            self.m_labelName:setString(CCCommonUtilsForLua:call("getNameById", data.value.itemId or data.value.id))
        end
    end
    self.m_nodeIcon:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.m_nodeIcon:setScale(0.8)
    -- self:setScale(0.8)
end

---------------------------------------------------
-- 一横宝石
local EquipmentGemDigRow = class("EquipmentGemDigRow", function() return cc.Layer:create() end)

function EquipmentGemDigRow:create(data, idx)
    local view = EquipmentGemDigRow.new()
    view:setData(data, idx)
    return view
end

function EquipmentGemDigRow:setData(data, idx)
    self:removeAllChildren()

    local _startIdx = (idx - 1) * GEM_COL + 1
    local _endIdx = _startIdx + GEM_COL - 1
    local _cellIdx = 0
    for i = _startIdx, _endIdx do
        if i > #data then
            break
        end

        local _cell = EquipmentGemDigCell.create(data[i])
        _cell:setPositionX(_cellIdx * CELL_WIDTH + 30)
        self:addChild(_cell)
        _cellIdx = _cellIdx + 1
    end
end

---------------------------------------------------
local PLIST_PROCESS = {
    {"baoshiwajuejindulizi_1"},
    {"baoshiwajuejindulizi_2"},
    {"baoshiwajuejindulizi_3"},
    {"baoshiwajuejindulizi_4a", "baoshiwajuejindulizi_4b"},
    {"baoshiwajuejindulizi_5a", "baoshiwajuejindulizi_5b"},
}
function EquipmentGemDigNewView:create()
    local view = EquipmentGemDigNewView.new()
    Drequire("game.equipment.gem.EquipmentGemDigNewView_ui"):create(view, 5)
    if view:initView() then
        return view
    end
end

function EquipmentGemDigNewView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")
    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGemUI_face")
    CCLoadSprite:call("loadDynamicResourceByName", "GemRefine_face")
    CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
end

function EquipmentGemDigNewView:initView()
    self.m_digTimes = 0
    if isFunOpenByKey("gem_hide_features") then
        --gem_hide_features开关开启怀旧服挖掘界面不显示
        return false
    end
    

	if FunOpenController:isUnlock("fun_gemDig", true) == false then
		return false
	end
    if not DynamicResourceController2:call("checkDynamicResource", "EquipmentGem_face") then	
        LuaController:flyHint("","",getLang("E100091"))  --E100091=领主大人，资源下载中，请稍后尝试操作。
        return false
    end

    self:registerTouchFuncs()

    -- 获取数据
    EquipmentGemCommand.reqOpenDig()

    local _viewSize = self.ui.m_nodeGem:getContentSize()
	self.m_tableView = cc.TableView:create(_viewSize)

	local cellSizeForTable = function(tab, idx)
		return self:cellSizeForTable(tab, idx)
	end
	local tableCellAtIndex = function(tab, idx)
		return self:tableCellAtIndex(tab, idx)
	end
	local numberOfCellsInTableView = function(tab)
		return self:numberOfCellsInTableView(tab)
	end

	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.ui.m_nodeGem:addChild(self.m_tableView)

    self.v_initFlyPosY = self.ui.m_nodeFlyGems:getPositionY()

    -- 适配iphoneX
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        -- self.ui.m_nodeBottom:setPositionY(self.ui.m_nodeBottom:getPositionY() + Cocos_iPhoneXBottomSpace)
    end

    self.ui.m_nodeTen:setVisible(CCCommonUtilsForLua:isFunOpenByKey("gem_ten"))

    if CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainAuct_face") then
        self.ui.m_marqJump:setString(getLang("50005001"))
        if self:timeNotOpen() then 
            self.ui.m_nodeCarnival:setVisible(false)
        else
            self.ui.m_nodeCarnival:setVisible(true)
        end
    end

    -- 宝石精炼
    if isFunOpenByKey("gem_refine") and isCrossServerNow() == false then
        self.ui.m_nodeRefine:setVisible(true)
        if self.ui.m_nodeCarnival:isVisible() == false then
            -- self.ui.m_nodeRefine:setPosition(self.ui.m_nodeCarnival:getPosition())
        end
    else
        self.ui.m_nodeRefine:setVisible(false)
    end

    local _node = Drequire('utils.commonAdNode'):create(AD_TYPE.DIG_GEM)
    if _node then
        self.ui.m_nodeAd:removeAllChildren()
        self.ui.m_nodeAd:addChild(_node)
    end

    return true
end

function EquipmentGemDigNewView:cellSizeForTable(tab, idx)
    if self.gemRecord then
        return 0, 0
    end
    idx = idx + 1
	if EquipmentGemController.DigGems == nil or idx > #EquipmentGemController.DigGems then
		return 0, 0
	end
	return 640, CELL_HEIGHT
end

function EquipmentGemDigNewView:tableCellAtIndex(tab, idx)
    if self.gemRecord then
        return nil
    end
    idx = idx + 1
    if EquipmentGemController.DigGems == nil or idx > #EquipmentGemController.DigGems then
		return nil
	end

	local cell = tab:dequeueCell()
    if cell then
		cell:setData(EquipmentGemController.DigGems, idx)
	else
		cell = EquipmentGemDigRow:create(EquipmentGemController.DigGems, idx)
	end
	return cell
end

function EquipmentGemDigNewView:numberOfCellsInTableView(tab)
    if self.gemRecord then
        return 0
    end
	if EquipmentGemController.DigGems then
		return math.ceil(#EquipmentGemController.DigGems / GEM_COL)
	end
	return 0
end

-- 刷新整个界面
function EquipmentGemDigNewView:refreshView()
    local _fileUtils = cc.FileUtils:getInstance()

    if self.gemRecord then
        
    else
        -- 顶部宝石
        if CCCommonUtilsForLua:isFunOpenByKey("gem_new") == false and EquipmentGemController.DigGems then
            local _lastOffset = self.m_tableView:getContentOffset()
            local _lastSize = self.m_tableView:getContentSize()
            self.m_tableView:reloadData()
            if #EquipmentGemController.DigGems > 2 * GEM_COL then
                local _curSize = self.m_tableView:getContentSize()
                if _curSize.height > _lastSize.height then
                        _lastOffset.y = _lastOffset.y + _lastSize.height - _curSize.height
                end
                self.m_tableView:setContentOffset(_lastOffset)
                local _curOffset = self.m_tableView:getContentOffset()

                if _curOffset.y ~= 0 then
                    if self.m_schedulerOffset then
                        self:getScheduler():unscheduleScriptEntry(self.m_schedulerOffset)
                        self.m_schedulerOffset = nil
                    end

                    self.offsetY = -(_curOffset.y / 5)
                    self.m_schedulerOffset = self:getScheduler():scheduleScriptFunc(function(dt) self:refreshOffset() end, 0.1, false)
                end
            end
        end
    end

    -- 图鉴红点
    self.ui.m_sprRedPoint:setVisible(atoi(EquipmentGemController.RedPoint) > 0)

    self:showGemFly()

    -- local _cur = atoi(EquipmentGemController.LuckyValue)
    EquipmentGemController:addExcavateCount(self.m_digTimes)
    local _cur = EquipmentGemController.m_excavateData.index
    
    local _atlas = string.format("%sdresource/sk_EquipmentGemSpine_face.atlas", _fileUtils:getWritablePath())
    if _fileUtils:isFileExist(_atlas) then
        -- 播放挖掘动画
        local _dropArray = EquipmentGemController.DropArray
        if _dropArray then
            local _jsonGem = string.format("%sdresource/skinparticle/gem.json", _fileUtils:getWritablePath())
            if _fileUtils:isFileExist(_jsonGem) then
                local _spine = IFSkeletonAnimation:call("create", _jsonGem, _atlas)
                if _spine then
                    self.ui.m_nodeAnim:removeAllChildren()
                    self.ui.m_nodeAnim:addChild(_spine)
                    if self.v_digPoint then
                        local _pos = self.ui.m_nodeAnim:convertToNodeSpace(self.v_digPoint)
                        _spine:setPosition(_pos)
                    end
                    local _animName = "mining"
                    for _,v in ipairs(_dropArray or {}) do
                        local _color = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","gem",v.id,"color"))
                        if _color >= 3 then --品质大于3认为是搞品质，播放特殊动画
                            _animName = "mining_zengqiang"
                            break
                        end
                    end
                    _spine:setAnimation(0, _animName, false)

                    local function CallBack(event)
                        if EquipmentGemController.m_excavateData.destory then
                            EquipmentGemController.m_excavateData.destory = false
                            self.ui.m_sprStone:setVisible(false)
                            local _json = string.format("%sdresource/skinparticle/kuangshi.json", _fileUtils:getWritablePath())
                            if _fileUtils:isFileExist(_json) then
                                local _spine = IFSkeletonAnimation:call("create", _json, _atlas)
                                if _spine then
                                    self.ui.m_nodeAnim:removeAllChildren()
                                    self.ui.m_nodeAnim:addChild(_spine)
                                    local function CallBack(event)
                                        self:refreshStoneAnim(_fileUtils, 5)
                                    end
                                    _spine:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
                                    _spine:setAnimation(0, "destroy", false)
                                end
                            end
                        else
                            -- 石头
                            self:refreshStoneAnim(_fileUtils, _cur)
                        end
                    end
                    _spine:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
                end
            end
        else
            self:refreshStoneAnim(_fileUtils, _cur)
        end
    end
    EquipmentGemController.DropArray = nil

    -- 免费倒计时
    if self.m_schedulerTime then
        self:getScheduler():unscheduleScriptEntry(self.m_schedulerTime)
        self.m_schedulerTime = nil
    end
    if EquipmentGemController.NextRcvTime and getTimeStamp() < EquipmentGemController.NextRcvTime then
        self:refreshTime()
        self.m_schedulerTime = self:getScheduler():scheduleScriptFunc(function(dt) self:refreshTime() end, 1, false)
    else
        -- 250074=免费次数:{0}
        self.ui.m_labelTime:setString(getLang("250074", string.join("/", EquipmentGemController.LeftFreeTimes, EquipmentGemController.MaxRcvdTimes)))
    end

    self:refreshItem()
end

function EquipmentGemDigNewView:addParticle(node, plist, noClear)
    if not noClear then
        node:removeAllChildren()
    end
    if table.isNilOrEmpty(plist) == false then
        for _,v in ipairs(plist or {}) do
            local plistPath = string.format("%sdresource/skinparticle/%s.plist", cc.FileUtils:getInstance():getWritablePath(), v)
            local particle = ParticleController:call("createParticleForLua", plistPath)
            if particle then
                node:addChild(particle)
            end
        end
    end
end

function EquipmentGemDigNewView:runNoticeAction(noticeTbl,noticeCellList)
	self.topIndex = self.topIndex % #noticeTbl
	for i, v in ipairs(noticeCellList) do
		local index = self.topIndex + i 
		local data = noticeTbl[index]
		if data then
			local actionTime = 0.4
			local dy = v:getPositionY() + self.cellHeight
			local function callBack()
				if dy >= 0 then
					v:setPositionY(- self.realShowNum * self.cellHeight)
					v:refreshCell(noticeTbl[index])
				end
			end
			local moveto = cc.MoveTo:create(actionTime, cc.p(0, dy))
			local func = cc.CallFunc:create(callBack)
			local sequence = cc.Sequence:create(moveto, func)
			v:runAction(sequence)
		end
	end
end

--self.ui.m_btnDig显示为挖掘还是免费挖掘
function EquipmentGemDigNewView:showFreeDig()
    local leftFreeTimes = atoi(EquipmentGemController.LeftFreeTimes)
    if leftFreeTimes > 0 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDig, getLang("134062")) -- 134062=免费挖掘
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDig, getLang("221290")) -- 221290=挖掘
    end
    local tInfo = ToolController:call("getToolInfoByIdForLua", EquipmentGemController:getDigItemid())
    local cnt = atoi(tInfo:call("getCNT"))
    if leftFreeTimes <= 0 and cnt <= 0 then
        self.ui.m_btnDig:setEnabled(false)
    else
        self.ui.m_btnDig:setEnabled(true)
    end
end

function EquipmentGemDigNewView:refreshStoneAnim(fileUtils, cur)
    self.ui.m_btnDig:stopAllActions()
    self:showFreeDig()

    -- 矿
    local _stoneFrame = CCLoadSprite:call("getSF", string.format("gem_stone%d.png", cur))
    if _stoneFrame then
        self.ui.m_sprStone:setVisible(true)
        self.ui.m_sprStone:setSpriteFrame(_stoneFrame)
    end

    -- 矿闪光动画
    local _json = string.format("%sdresource/skinparticle/kuangshi.json", fileUtils:getWritablePath())
    local _atlas = string.format("%sdresource/sk_EquipmentGemSpine_face.atlas", fileUtils:getWritablePath())
    if fileUtils:isFileExist(_json) and fileUtils:isFileExist(_atlas) then
        local _spine = IFSkeletonAnimation:call("create", _json, _atlas)
        if _spine then
            self.ui.m_nodeAnim:removeAllChildren()
            self.ui.m_nodeAnim:addChild(_spine)
            _spine:setAnimation(0, string.format("twinkle%d", cur), true)
        end
    end
end

function EquipmentGemDigNewView:refreshOffset()
    local _curOffset = self.m_tableView:getContentOffset()
    _curOffset.y = _curOffset.y + self.offsetY
    if _curOffset.y >= 0 then
        _curOffset.y = 0
        if self.m_schedulerOffset then
            self:getScheduler():unscheduleScriptEntry(self.m_schedulerOffset)
            self.m_schedulerOffset = nil
        end
    end
    self.m_tableView:setContentOffset(_curOffset)
end

function EquipmentGemDigNewView:refreshTime()
    local _stamp = getTimeStamp()
    if _stamp < EquipmentGemController.NextRcvTime then
        self.ui.m_labelTime:setString(getLang("169936", format_time(EquipmentGemController.NextRcvTime - _stamp)) .. string.format("\t%d/%d", atoi(EquipmentGemController.LeftFreeTimes), atoi(EquipmentGemController.MaxRcvdTimes)))
    else
        if self.m_schedulerTime then
            self:getScheduler():unscheduleScriptEntry(self.m_schedulerTime)
            self.m_schedulerTime = nil
            -- 获取数据
            EquipmentGemCommand.reqOpenDig()
        end
    end
end

function EquipmentGemDigNewView:refreshItem()
    local tInfo = ToolController:call("getToolInfoByIdForLua", EquipmentGemController:getDigItemid())
    if tInfo then
        -- 当前次数/免费最大上限(挖掘道具数量)
        self.ui.m_labelDigCount:setString(tInfo:call("getCNT"))   -- 221262=挖掘次数
        self.ui.m_btnDig:stopAllActions()
        self:showFreeDig()
    end
end

function EquipmentGemDigNewView:showGemFly()
    local _dropArray = EquipmentGemController.DropArray
    if _dropArray then
        self.ui.m_nodeFlyGems:removeAllChildren()
        self.ui.m_nodeFlyGems:stopAllActions()
        self.ui.m_nodeFlyGems:setPositionY(self.v_initFlyPosY)
        local _totalDrop = #_dropArray
        local _cellCntOneLine = 4
        local _lineCnt = math.ceil(_totalDrop / _cellCntOneLine)

        for i,v in ipairs(_dropArray or {}) do
            local _cell = EquipmentGemDigCell.create(v, true)
            local _index = i - 1
            local _curline = math.floor(_index / _cellCntOneLine)
            _cell:setPositionY(-_curline * 160)
            if _curline + 1 < _lineCnt then
                _cell:setPositionX( (-(_cellCntOneLine - 1) / 2.0 + (_index % _cellCntOneLine)) * 100 - 60)
            else
                local _nowCnt = _totalDrop - _curline * _cellCntOneLine
                _cell:setPositionX( (-(_nowCnt - 1) / 2.0 + (_nowCnt - 1 - (_totalDrop - _index - 1))) * 100 - 60)
            end

            self.ui.m_nodeFlyGems:addChild(_cell)
        end

        local _move = cc.MoveBy:create(0.8, ccp(0, 100))
        local function laFunc()
            self.ui.m_nodeFlyGems:removeAllChildren()
        end
        local _fun = cc.CallFunc:create(laFunc)
        self.ui.m_nodeFlyGems:runAction(cc.Sequence:create(_move, _fun))
    end
end

function EquipmentGemDigNewView:onEnter()
	registerScriptObserver(self, self.refreshItem, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshView, "EquipmentGemDigView:refreshView")
    self:refreshView()
end

function EquipmentGemDigNewView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "EquipmentGemDigView:refreshView")
    if self.m_schedulerTime then
        self:getScheduler():unscheduleScriptEntry(self.m_schedulerTime)
        self.m_schedulerTime = nil
    end
    if self.m_schedulerOffset then
        self:getScheduler():unscheduleScriptEntry(self.m_schedulerOffset)
        self.m_schedulerOffset = nil
    end
end

-- 点击返回按钮
function EquipmentGemDigNewView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
    EquipmentGemController.curNoticeIdx = 0
end

-- 点击FAQ
function EquipmentGemDigNewView:onClickBtnFaq()
    LuaController:call("showFAQ","45312")
end

-- 点击宝箱1
function EquipmentGemDigNewView:onClickBtnBox1()
    local view = Drequire("game.CommonPopup.ToolNumSelectView"):createByData({ id = BOX_ITEMID[1]})
    PopupViewController:addPopupView(view)
end

-- 点击宝箱2
function EquipmentGemDigNewView:onClickBtnBox2()
    local view = Drequire("game.CommonPopup.ToolNumSelectView"):createByData({ id = BOX_ITEMID[2]})
    PopupViewController:addPopupView(view)
end

-- 点击宝箱2
function EquipmentGemDigNewView:onClickBtnBox3()
    local view = Drequire("game.CommonPopup.ToolNumSelectView"):createByData({ id = BOX_ITEMID[3]}) 
    PopupViewController:addPopupView(view)
end

-- 点击图鉴按钮
function EquipmentGemDigNewView:onClickBtnBuff()
    if isFunOpenByKey("gembook_on") then
        local view = Drequire("game.equipment.gem.EquipmentGemBuffView2").create()
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.equipment.gem.EquipmentGemBuffView").create()
        PopupViewController:addPopupInView(view)
    end
end

-- 点击升级按钮
function EquipmentGemDigNewView:onClickBtnUpgrade()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("EquipmentBagView"), "name")
    dict:setObject(CCString:create("0"), "isFromWorkshop")
    dict:setObject(CCString:create("2"), "defaultTab")
    LuaController:call("openPopViewInLua", dict)
end

-- 点击镶嵌按钮
function EquipmentGemDigNewView:onClickBtnInlay()
    self:enterRefine(3)
end

-- 显示概率
function EquipmentGemDigNewView:onClickBtnRate()
    self:showDigRate(atoi(EquipmentGemController.LuckyValue) + 1, false)
end

function EquipmentGemDigNewView:showDigRate(index, isOpen)
    local view = Drequire("game.equipment.gem.EquipmentGemRateNewDialog").create()
    PopupViewController:addPopupView(view)
end

-- 点击挖掘
function EquipmentGemDigNewView:onClickBtnDig()
    self:doDig()
end

-- 点击购买道具
function EquipmentGemDigNewView:onClickBtnAdd()
    CCLoadSprite:call("loadDynamicResourceByName", "DarkCivilization_face")
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(EquipmentGemController:getDigItemid())
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

-- 点击10次挖掘
function EquipmentGemDigNewView:onClickBtnTen()
    self.ui.m_sprTenSelect:setVisible(not self.ui.m_sprTenSelect:isVisible())
end

function EquipmentGemDigNewView:onClickBtnRare()
    local view = Drequire("game.equipment.gem.EquipmentGemRareDialog"):create()
    PopupViewController:addPopupView(view)
end

function EquipmentGemDigNewView:onClickBtnMore()
    local view = Drequire("game.activity.battlepass6.BattlePassNoticeView"):create(EquipmentGemController.NoticeHistoryArray)
	PopupViewController:addPopupView(view)
end

function EquipmentGemDigNewView:onClickBtnRefine()
    self:enterRefine()
end

function EquipmentGemDigNewView:enterRefine(tab)
    EquipmentGemController:openEquipmentGemRefineView(tab)
end

function EquipmentGemDigNewView:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_nodeDig, x, y) then
        return true
    else
        for index = 0, 4 do
            if isTouchInsideVis(self.ui[string.format("m_gemProcess%d", index)], x, y) then
                return true
            end
        end
    end
    return false
end

function EquipmentGemDigNewView:onTouchMoved(x, y)
end

function EquipmentGemDigNewView:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_nodeDig, x, y) then
        self:doDig(cc.p(x, y))
    else
        for index = 0, 4 do
            if isTouchInsideVis(self.ui[string.format("m_gemProcess%d", index)], x, y) then
                self:showDigRate(index + 1, true)
                break
            end
        end
    end
end

function EquipmentGemDigNewView:doDig(point)
    if isCrossServerNow() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("50005021"))    --50005021=跨服期间禁止挖掘宝石
        return
    end
    if self.ui.m_btnDig:isEnabled() then
        self.ui.m_btnDig:setEnabled(false)
        self.v_digPoint = point
        local _digTimes = self.ui.m_sprTenSelect:isVisible() and 10 or 1
        local _gemCount = 0
        if EquipmentGemController.Gems then
            _gemCount = #EquipmentGemController.Gems
        end
        if _gemCount + _digTimes > atoi(EquipmentGemController.MaxGemNum) then
            -- 221281=您的宝石已达到最大数量，无法继续获取
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("221281"))
        else
            local _canDigTimes = atoi(EquipmentGemController.LeftFreeTimes)
            local tInfo = ToolController:call("getToolInfoByIdForLua", EquipmentGemController:getDigItemid())
            if tInfo then
                _canDigTimes = _canDigTimes + tInfo:call("getCNT")
            end
            if _canDigTimes < _digTimes then
                CCLoadSprite:call("loadDynamicResourceByName", "DarkCivilization_face")
                local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(EquipmentGemController:getDigItemid())
                if view then
                    PopupViewController:call("addPopupView", view)
                else
                    -- 221352=剩余挖掘次数不够
                    CCCommonUtilsForLua:call("flyHint", "", "", _lang("221352"))
                end
            else
                self.m_digTimes = _digTimes
                EquipmentGemCommand.reqDig(_digTimes)
            end

            self.ui.m_btnDig:stopAllActions()
            local delayTime = cc.DelayTime:create(3)
            local fun = cc.CallFunc:create(function()
                self:showFreeDig()
            end)
            local seq = cc.Sequence:create(delayTime, fun)
            self.ui.m_btnDig:runAction(seq)
        end
    end
end

function EquipmentGemDigNewView:onClickBtnJump()
    local view = Drequire("game.activity.EveryoneDigGem.EveryoneDigGemView"):create()
    PopupViewController:call("addPopupInView", view)
end

function EquipmentGemDigNewView:getActId()
    return "57556"
end

function EquipmentGemDigNewView:timeNotOpen()
    local actId = self:getActId()
    return not ActivityController.getInstance():isActivityOpenWithTime(actId)
end

return EquipmentGemDigNewView