local AbyssWarFormationView = class("AbyssWarFormationView", function( )
	return PopupBaseView:create()
end)


function AbyssWarFormationView:create()
    local view = AbyssWarFormationView.new()
    Drequire("game.AbyssWar.AbyssWarFormationView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end


function AbyssWarFormationView:ctor()
  
 
end


--miniMap
function AbyssWarFormationView:initView()
     

    self.m_tmpArray = {} 
    local view_size = self:getContentSize()
    local bg_size   = self.ui.m_viewBg_bk:getContentSize()
    self.ui.m_viewBg_bk:setScaleX(view_size.width / bg_size.width)
    self.ui.m_viewBg_bk:setScaleY(view_size.height / bg_size.height)

    self:addSetingNode()
    self:addMarchTypeNode()

    local list_size = self.ui.m_infoList:getContentSize()
    self.m_tabView = cc.TableView:create(list_size)
    self.m_tabView:setTag(1234)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(function(table, idx)  return self:cellSizeForTable(table, idx)     end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(function(table)       return self:numberOfCellsInTableView(table)  end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(function(table, idx)  return self:tableCellAtIndex(table, idx)     end, cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_infoList:addChild(self.m_tabView, 1)
    
    self.ui.m_marchBtn:setEnabled(false)
    
    local name  =  AbyssWarController:getInstance():getAreaInfo().name
     self.ui.m_labelTitle:setString(getLang(name))
    --self:updateArmsList()
    self.isInGuide = false
    return true
end

function AbyssWarFormationView:updateArmsList()

    self.m_tmpArray =  AbyssWarController:getInstance():getFormationArmyList(AbyssWarController:getInstance().currAreadId)
    self.m_armyTypeInfo:refresh(AbyssWarController:getInstance().m_SelectArmy)
    self:sortTmpArrayByLv()
    self.m_tabView:reloadData()
    self:updateFightButton()

    LuaScriptGuideController:getInstance():push("54073585")
   -- self.m_tabView:reloadData()
end
function AbyssWarFormationView:addSetingNode()
   local receiver = {}
        -- CCSafeNotificationCenter:postNotification("msg_soilderSet_getData", receiverDict)
        require("game.setting.SoildersMarchSettingController").getInstance():addSetNodeForLua(receiver, true,nil,cc.c3b(182,158,119))
        self.m_marchSettingNode = receiver["node"]
        if self.m_marchSettingNode then
            local size = self.m_marchSettingNode:getContentSize();
            local listSize = self.ui.m_infoList:getContentSize();
            local height = listSize.height - size.height;
            local pos = cc.p(listSize.width/2 + self.ui.m_infoList:getPositionX(), height + self.ui.m_infoList:getPositionY() + 65)
            self.m_marchSettingNode:setPosition(pos)
            self.ui.m_infoList:getParent():addChild(self.m_marchSettingNode)
            self.ui.m_infoList:setContentSize(CCSize(listSize.width, height))
        end

        self.m_lvSet = tonumber(receiver["lvSet"])
        self.m_soilder_perSet = tonumber(receiver["perSet"])    
        self.m_lvOrderSet = receiver["lvOrderSet"]
        self.m_typeOrderSet = receiver["typeOrderSet"]
        self.m_numOrderSet = receiver["numOrderSet"]
end

function AbyssWarFormationView:addMarchTypeNode()
    
     self.m_armyTypeInfo = Drequire("game.CommonPopup.MarchArmyTypeInfo"):create(cc.c3b(246,232,154));
    if self.m_armyTypeInfo then   
        if self.m_marchSettingNode then
            local posY = self.m_marchSettingNode:getPositionY()
            self.m_armyTypeInfo:setPosition(cc.p(320, posY - 35))
        else
            local listSize = self.ui.m_infoList:getContentSize()
            local height = listSize.height + 50
            self.m_armyTypeInfo:setPosition(cc.p(320, height + self.ui.m_infoList:getPositionY()))
        end        
        self.ui.m_infoList:getParent():addChild(self.m_armyTypeInfo)
    end        
end

function AbyssWarFormationView:cellSizeForTable(table, idx)
    return 620, 125
end

function AbyssWarFormationView:tableCellAtIndex(table, idx)
    if idx >= #self.m_tmpArray then
        return nil
    end
    
    local maxForceNum = self:getMaxSoilderNum()
    local cell = table:dequeueCell()
   
    if idx < #self.m_tmpArray then
        local gid = self.m_tmpArray[idx+1]
        local num =  AbyssWarController:getInstance().m_SelectArmy[gid] or 0
        if cell then
            cell:setData(gid, num, maxForceNum,idx)
            cell:setTag(idx)
        else 
            local changeBack = function(armId,num)
                self:updateChangeNum(armId,num)
            end 
            cell = Drequire("game.AbyssWar.AbyssWarSoldierCell"):create(self, gid, num, maxForceNum,1,changeBack,idx)
            cell:setTag(idx)
        end
    end
    return cell
end

--百分比设置，只按百分比算
function AbyssWarFormationView:getMaxSoilderNum()
    return 100
end 

function AbyssWarFormationView:numberOfCellsInTableView(table)
    return #self.m_tmpArray
end

function AbyssWarFormationView:updateFightButton()
    local total = 0 
    for key, value in pairs(AbyssWarController:getInstance().m_SelectArmy) do
        if (value > 0) then
            total = total + value
        end
    end
    Dprint("@@@@total = " .. total)
    self.ui.m_marchBtn:setEnabled(total >= self:getMaxSoilderNum())

    if total >= self:getMaxSoilderNum() and not self.isInGuide then
        LuaScriptGuideController:getInstance():push("54073586")
        self.isInGuide = true
    else
        -- body
        self.isInGuide = false
    end
end 
function AbyssWarFormationView:updateChangeNum(armId,num)
    if self.m_armyTypeInfo then
        self.m_armyTypeInfo:refresh(AbyssWarController:getInstance().m_SelectArmy)
    end
    self:updateFightButton()
    
end

function  AbyssWarFormationView:soilderSetUpdate(ref)
    if (ref == nil) then
        return
    end

    local receiver = dictToLuaTable(ref)
    if (receiver == nil) then
        return
    end

    local cInt1 = tonumber(receiver["lvSet"])
    if cInt1 then
        self.m_lvSet = cInt1
        -- self:unselectAll()
        -- self:generateData()
        -- self:onClickQuickBtn(nil, cc.CONTROL_EVENTTYPE_TOUCH_DOWN)
    end
    
    local cInt2 = tonumber(receiver["perSet"])
    if cInt2 then
        self.m_soilder_perSet = cInt2
    end
    
    local cBool1 = receiver["lvOrderSet"]
    if cBool1 ~= nil then
        self.m_lvOrderSet = cBool1
       -- self:sendBiEventByFunctionKey("BattleView", {tag = "clickSortByLevel",uid=PlayerInfoController:getUid(), time=getTimeStamp(), marchType = self.m_bType})
        self:sortTmpArrayByLv()
    end
    
    local cBool2 = receiver["typeOrderSet"]
    if cBool2 ~= nil then
        self.m_typeOrderSet = cBool2
        --self:sendBiEventByFunctionKey("BattleView", {tag = "clickSortBySoldierType",uid=PlayerInfoController:getUid(), time=getTimeStamp(), marchType = self.m_bType})
        self:sortTmpArrayByType()
    end
    
    local cBool3 = receiver["numOrderSet"]
    if cBool3 ~= nil then
        self.m_numOrderSet = cBool3
        --self:sendBiEventByFunctionKey("BattleView", {tag = "clickSortBySoldierNum",uid=PlayerInfoController:getUid(), time=getTimeStamp(), marchType = self.m_bType})
        self:sortTmpArrayByNum()
    end
    
    self.m_tabView:reloadData()
end

-- 按指定字段排序
function AbyssWarFormationView:sortTmpArrayByLv()
    local compare = function (armgId1, armgId2)
        local lvRank1 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId1, "level_rank")) or 0
        local lvRank2 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId2, "level_rank")) or 0
        -- true代表升序 false降序
        if self.m_lvOrderSet then
            return lvRank1 < lvRank2
        else 
            return lvRank2 < lvRank1
        end
    end
    
    table.sort(self.m_tmpArray, compare)
end

function AbyssWarFormationView:sortTmpArrayByType()
    local compare = function (armgId1, armgId2)
        local armRank1 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId1, "arms_rank")) or 0
        local armRank2 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId2, "arms_rank")) or 0
        if self.m_typeOrderSet then
            return armRank1 < armRank2
        else 
            return armRank2 < armRank1
        end
    end
    
    table.sort(self.m_tmpArray, compare)
end

function AbyssWarFormationView:sortTmpArrayByNum()
    local compare = function (armgId1, armgId2)
       
        local armNum1 = AbyssWarController:getInstance().m_SelectArmy[armgId1] or 0
        local armNum2 =  AbyssWarController:getInstance().m_SelectArmy[armgId2] or 0
        if self.m_numOrderSet then
            return armNum1 < armNum2
        else 
            return armNum2 < armNum1
        end
    end
    
    table.sort(self.m_tmpArray, compare)
end

function AbyssWarFormationView:onClickQuickBtn()

    AbyssWarController:getInstance().m_SelectArmy = {}
    AbyssWarController:getInstance().armysFormation = {}

    self.m_tabView:reloadData()
   -- self.ui.m_marchBtn:setEnabled(false)

     if self.m_armyTypeInfo then
        self.m_armyTypeInfo:refresh(AbyssWarController:getInstance().m_SelectArmy)
    end
    self:updateFightButton()

end 
function AbyssWarFormationView:onClickMarchBtn()
     
    local parts = {} 
    for k,v in pairs(AbyssWarController:getInstance().m_SelectArmy) do
        if tonumber(v) > 0 then
                table.insert(parts,k .. "," .. v )
        end 
    end
    local formation = table.concat(parts, "|")
    AbyssWarController:getInstance():requestSaveFormation(formation)
    self.ui.m_marchBtn:setEnabled(false)
    --self:onClickBtnBack()
end 
function AbyssWarFormationView:onEnter()
     LuaScriptGuideController:getInstance():addUI("Abysswar_Atk_Btn", self.ui.m_marchBtn)
    registerScriptObserver(self, self.soilderSetUpdate , MessageType.MSG_SOILDERSET_UPDATE)
     gNotifierCenter:listen("AbyssWar.getFormation", self.updateArmsList, self)
     gNotifierCenter:listen("AbyssWar_fight", self.onClickBtnBack, self)
     AbyssWarController:getInstance():requestFormation(AbyssWarController:getInstance():getCurrAreadIdAndType())

    
end

function AbyssWarFormationView:onExit()
     unregisterScriptObserver(self, MessageType.MSG_SOILDERSET_UPDATE)
       gNotifierCenter:ignore("AbyssWar.getFormation", self.updateArmsList, self)
       gNotifierCenter:ignore("AbyssWar_fight", self.onClickBtnBack, self)
end

function AbyssWarFormationView:onClickBtnBack()
 --   PopupViewController:call("goBackPopupView")
   -- self:call("goBackPopupView")
   self:call("closeSelf")
end
return AbyssWarFormationView