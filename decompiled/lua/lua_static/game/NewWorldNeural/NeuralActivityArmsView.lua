

local NeuralActivityArmsView = class('NeuralActivityArmsView', function ( )
    return PopupBaseView:create()
end)

local iconCellWidth = 84
local colorMap = {
    chose = cc.c3b(251, 235, 187),
    normal = cc.c3b(166, 171, 176)
}

local NeuralActivityArmsCell = class("NeuralActivityArmsCell", cc.Layer)

--- @return number|nil 1步兵 2骑兵 3弓兵 4车兵
local function getArmyCategoryIndex(armType)
    armType = tonumber(armType)
    if not armType then
        return nil
    end
    if armType == ArmEnumType.ARM_BU or armType == ArmEnumType.ARM_QIANG then
        return 1
    end
    if armType == ArmEnumType.ARM_RIDE or armType == ArmEnumType.ARM_RIDE_SHE then
        return 2
    end
    if armType == ArmEnumType.ARM_GONG or armType == ArmEnumType.ARM_NU then
        return 3
    end
    if armType == ArmEnumType.ARM_TOU_SHI_BING or armType == ArmEnumType.ARM_CHE then
        return 4
    end
    return nil
end

--- 百分比两位小数；该大类兵力 > 0 且折算占比 &lt; 0.01% 时至少显示 0.01%
local function formatArmyCategoryPercent(countForType, totalAll)
    if totalAll <= 0 or countForType <= 0 then
        return "0.00%"
    end
    local p = countForType / totalAll * 100
    local text = string.format("%.2f", p)
    local shown = tonumber(text)
    if countForType > 0 and shown < 0.01 then
        return "0.01%"
    end
    return text .. "%"
end

-- m_pLabelTTF2：随 Tab 兵种大类切换（1步 2骑 3弓 4车）
local ARM_CATEGORY_SUBTITLE_LANG_IDS = {"53169842", "53169843", "53169844", "53169845"}

local function applyArmyCategorySubtitleLabel(ui, categoryIndex)
    if not ui or not ui.m_pLabelTTF2 or not ui.m_pLabelTTF2.setString then
        return
    end
    local idx = math.max(1, math.min(4, tonumber(categoryIndex) or 1))
    ui.m_pLabelTTF2:setString(getLang(ARM_CATEGORY_SUBTITLE_LANG_IDS[idx]))
end

local function buildPlayerRowForCategory(battle, countForCategory, categoryIndex)
    return {
        uid = battle.uid or battle.m_uid,
        name = battle.name or battle.m_name or battle.playerName,
        pic = battle.pic or battle.m_pic,
        picfraId = battle.picfraId or battle.m_picfraId,
        picVer = battle.picVer or battle.m_picVer,
        race = battle.race or battle.m_race,
        count = countForCategory,
        armCategoryIndex = categoryIndex,
        -- 与 NewWorldNeuralinfoView:m_members 中行键一致，用于返回后定位列表并展开
        _selectKey = battle._selectKey and tostring(battle._selectKey) or nil,
    }
end

-- 兵种大类 1步 2骑 3弓 4车 → Common/NeutralOp_face.plist（与 NeuralActivityArmsCell.ccb 中 m_pSpriteArmType 一致）
local ARM_CATEGORY_NEUTRAL_ICON = {
    "neutral_icon_bubing.png",
    "neutral_icon_qibing.png",
    "neutral_icon_gongbing.png",
    "neutral_icon_chebing.png",
}

local function applyNeutralOpArmTypeSprite(spr, categoryIndex)
    if not spr then
        return
    end
    local idx = math.max(1, math.min(4, tonumber(categoryIndex) or 1))
    local pic = ARM_CATEGORY_NEUTRAL_ICON[idx]
    if not pic then
        return
    end
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralOp_face")
    local fileName = pic
    if not string.find(fileName, "%.png$") then
        fileName = fileName .. ".png"
    end
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(fileName)
    if frame then
        spr:setSpriteFrame(frame)
        return
    end
    local sf = CCLoadSprite:call("getSF", fileName)
    if sf then
        spr:setSpriteFrame(sf)
    end
end

function NeuralActivityArmsView:create(params)
    local view = NeuralActivityArmsView.new()
    Drequire("game.NewWorldNeural.NeuralActivityArmsView_ui"):create(view,0)
    if view:initView(params) then
        return view
    end
end

function NeuralActivityArmsView:initView(params)
	self:registerTouchFuncs()
	self.ui.m_titleLabel:setString(getLang("53169841"))

   self:initTableView()
	self:setRateBySoldiers(params, true)
	   self:updateChose(1)
	return true
end

function NeuralActivityArmsView:updateView()
  
	self:initTableView()
end
function NeuralActivityArmsView:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function NeuralActivityArmsView:onCloseButtonClick()
    self:playClickSound()
    self:closeSelf()
end

function NeuralActivityArmsView:onTypeBtn1Click()
    self:playClickSound()
     self:updateChose(1)
end 

function NeuralActivityArmsView:onTypeBtn2Click()
    self:playClickSound()
     self:updateChose(2)
end 

function NeuralActivityArmsView:onTypeBtn3Click()
    self:playClickSound()
     self:updateChose(3)
end 

function NeuralActivityArmsView:onTypeBtn4Click()
    self:playClickSound()
    self:updateChose(4)
end 

function NeuralActivityArmsView:updateChose( _index )
    self.m_choseIndex = _index
    
    for index = 1,4 do
        self.ui["m_pTypeBtn"..index]:setEnabled(index ~= self.m_choseIndex)
        local color = index == self.m_choseIndex and colorMap.chose or colorMap.normal
        self.ui["m_pLabelRank"..index]:setColor(color)     
    end

    if self.m_playersByArmyCategory then
        self.armList = self.m_playersByArmyCategory[self.m_choseIndex] or {}
        if self.m_tableView then
            self.m_tableView:reloadData()
        end
    end

    applyArmyCategorySubtitleLabel(self.ui, self.m_choseIndex)

end 
function NeuralActivityArmsView:initTableView()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode:addChild(self.m_tableView)
    end 
	--self.m_tableView:reloadData()
end 

--- battleInfos: 每项为一名玩家/参战单位，含 soldiers（多条兵种）
--- 顶部百分比：四大类全员汇总；列表：当前选中大类下每名玩家在该类的兵力合计（playersByCategory）
function NeuralActivityArmsView:setRateBySoldiers(battleInfos, _isRound)
    battleInfos = battleInfos or {}
    local armyTypes = {0, 0, 0, 0}
    local playersByCategory = {{}, {}, {}, {}}
    local total = 0

    for _, battle in pairs(battleInfos) do
        local sums = {0, 0, 0, 0}
        local soldiers = battle and battle.soldiers
        if type(soldiers) == "table" then
            for _, s in pairs(soldiers) do
                local armyId = s.armyId or s.army_id
                local count = tonumber(s.count or s.num or 0) or 0
                if armyId and count > 0 then
                    if self.m_soldierId and tostring(armyId) == tostring(self.m_soldierId) then
                        -- skip excluded soldier id if configured
                    else
                        local arm = CCCommonUtilsForLua:getPropById(armyId, "arm")
                        local catIdx = getArmyCategoryIndex(arm)
                        if catIdx then
                            sums[catIdx] = sums[catIdx] + count
                        end
                    end
                end
            end
        end
        for i = 1, 4 do
            armyTypes[i] = armyTypes[i] + sums[i]
            total = total + sums[i]
            if sums[i] > 0 then
                table.insert(playersByCategory[i], buildPlayerRowForCategory(battle, sums[i], i))
            end
        end
    end

    local percentsNum = {0, 0, 0, 0}
    for i = 1, 4 do
        if total > 0 then
            percentsNum[i] = armyTypes[i] / total * 100
        end
        local label = self.ui["m_pLabelRank" .. i]
        if label and label.setString then
            label:setString(formatArmyCategoryPercent(armyTypes[i], total))
        end
    end

    self.m_armyTypeTotals = armyTypes
    self.m_armyTypePercents = percentsNum
    self.m_playersByArmyCategory = playersByCategory
    self.m_armyGrandTotal = total
end

function NeuralActivityArmsView:cellSizeForTable(tab, idx)

	return 560,120
end 
function NeuralActivityArmsView:numberOfCellsInTableView(tab)
	return #self.armList
end 
function NeuralActivityArmsView:tableCellAtIndex(tab, idx)

	if idx >= #self.armList then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.armList[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = NeuralActivityArmsCell:create(self)
	end

	cell:refreshCell(itemData)

	return cell

end 


function NeuralActivityArmsView:onTouchBegan( x,y )
    self.touchType = 0
    self.m_touchMovedFar = false
    self.m_touchStartPt = cc.p(x, y)
    local list = self.ui.m_listNode
    if list and isTouchInside(list, x, y) then
        self.touchType = 1
        return false
    end
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        self.touchType = 1
    end
    return true
end

function NeuralActivityArmsView:onTouchMoved(x, y)
    if not self.m_touchStartPt then
        return
    end
    local dis = 10
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        dis = 20
    end
    if cc.pGetDistance(self.m_touchStartPt, cc.p(x, y)) > dis then
        self.m_touchMovedFar = true
    end
end

function NeuralActivityArmsView:onTouchEnded( x,y )
    if self.m_touchMovedFar then
        return
    end
    if not isTouchInside(self.ui.m_touchLayer, x, y) and self.touchType ~= 1 then
        self:onClickBack()
    end
end

function NeuralActivityArmsView:onClickBack(  )
    self:call("closeSelf")
end


function NeuralActivityArmsView:onEnter( ... )
	-- body
	
end


function NeuralActivityArmsView:onExit( ... )

end

--- 跳转回驻军详情列表：关闭本弹窗并通知底层 NewWorldNeuralinfoView 展开对应玩家行
function NeuralActivityArmsView:onArmCellJumpGo(parmas)
    if self.m_touchMovedFar then
        return
    end
    self:playClickSound()
    local selectKey = parmas and parmas._selectKey
    self:call("closeSelf")
    if selectKey then
        gNotifierCenter:trigger("NeuralActivity.jumpToMemberDetail", selectKey)
    end
end


function NeuralActivityArmsCell:create(ownerView)
    local view = NeuralActivityArmsCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NeuralActivityArmsCell.ccbi",0,nil,true,{"onlButtonGo"})

    view.m_ownerView = ownerView
    if view:initView(ownerView) then
        return view
    end
end

function NeuralActivityArmsCell:initView(owner)

	self.m_owner = owner
	self.m_ownerView = owner
    
    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)
    
    return true
end 

function NeuralActivityArmsCell:refreshCell(parmas)
    self.parmas = parmas
    local displayName = parmas.name or parmas.playerName or parmas.m_name or ""
    local cnt = tonumber(parmas.count) or 0
    self.ui.m_nameTxt:setString(displayName)
    self.ui.m_pLabelNum:setString(CC_CMDITOA(cnt))

    local catIdx = tonumber(parmas.armCategoryIndex) or 1
    catIdx = math.max(1, math.min(4, catIdx))
    if self.ui.m_pSpriteArmType then
        applyNeutralOpArmTypeSprite(self.ui.m_pSpriteArmType, catIdx)
    end

    if self.ui.m_pNodeArm then
        self.ui.m_pNodeArm:setVisible(false)
    end

    local uid = parmas.uid or parmas.m_uid
    if self.ui.m_icon then
        self.ui.m_icon:removeAllChildren()
        self.ui.m_icon:setVisible(true)
        if uid then
            local headIcon =
                CCCommonUtilsForLua:call(
                "makeUserHeadIcon",
                uid,
                parmas.pic or parmas.m_pic or "",
                parmas.picfraId or parmas.m_picfraId or "",
                parmas.picVer or parmas.m_picVer or 0,
                84
            )
            if headIcon then
                headIcon:setScale(0.84)
                self.ui.m_icon:addChild(headIcon)
            end
        end
    end 
end

 
--  local rwd = GlobalData:call("getCachedRewardData", id)
--             local rwdData = arrayToLuaTable(rwd)
function NeuralActivityArmsCell:onlButtonGo(pSender, event)
    local view = self.m_ownerView
    if view and view.onArmCellJumpGo then
        view:onArmCellJumpGo(self.parmas)
    end
end

function NeuralActivityArmsCell:onEnter()
	
end 

function NeuralActivityArmsCell:onExit()
   
end 

return NeuralActivityArmsView