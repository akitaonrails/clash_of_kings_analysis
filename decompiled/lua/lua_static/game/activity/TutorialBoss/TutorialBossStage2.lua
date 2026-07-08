-- @Author: yanwei
-- @Date: 2022-07-21 18:06:16
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-21 18:06:16
-- 新手boss 阶段2
local TutorialBossStage2 = class('TutorialBossStage2', cc.Node)
local TutorialBossBoxCell = class('TutorialBossBoxCell', cc.TableViewCell)
local Utils = Drequire('game.formationTrain.utils.Utils')

function TutorialBossStage2:create(conSize, control)
    local node = TutorialBossStage2.new()
    local ccbFile = "TutorialBossStage2"
    if control.m_innerConfig.ccb2 ~= nil then 
        ccbFile = control.m_innerConfig.ccb2
    end
    if control.m_innerConfig.loadface ~= nil then 
        CCLoadSprite:call("loadDynamicResourceByName", control.m_innerConfig.loadface)
    end
    CCBLoadFile(ccbFile, node, conSize)
    if node:initView(control) then
        return node
    end
end

function TutorialBossStage2:initView(control)
    registerNodeEventHandler(self)
    self.control = control or TutorialBossController:getInstance()
    self.bossModel = self.control:getBossModel()
    self.m_dataList = {}
    self.dialog = self.control:getInnerCfgByKey("dialog2")
    self.m_tableView = Utils.createTableView({owner=self,parent=self.m_nodeList})


    self.m_lbState:setString(getLang(self.dialog["m_lbState"]))
    self.m_lb1:setString(getLang(self.dialog["m_lb1"]))
    self.m_lbBlood:setString(getLang(self.dialog["m_lbBlood"]))
    self.m_lblTitle:setString(getLang(self.dialog["m_lblTitle"]))
    self.m_lb3:setString(getLang(self.dialog["m_lb3"]))
    self.m_lb4:setString(getLang(self.dialog["m_lb4"]))

    return true
end

function TutorialBossStage2:refreshView()
    -- 刷新
    self:refreshHP()
    --box
    self.m_dataList = self.bossModel:getBoxList()
    Utils.reloadData(self.m_tableView)
    local dailyRewardCount = self.bossModel:getBossDataByKey('dailyRewardCount')
    self.m_lblBox:setString(getLang(self.dialog["m_lblBox"], dailyRewardCount))
end

function TutorialBossStage2:refreshHP()
    -- 刷新血量
    local bloods = {self.m_clipBlood1, self.m_clipBlood2, self.m_clipBlood3}
    for i,v in ipairs(bloods) do
        v:setVisible(false)
    end
    local total = self.control:getDataConfig(self.control:getInnerCfgByKey('dataconfig_stage2'), 'k1')
    total = tonumber(total) or 1 --总管数
    local maxHP = self.bossModel:getBossDataByKey('maxHP')
    maxHP = tonumber(maxHP) or 1
    maxHP = math.max(maxHP, 1)
    local curHP = self.bossModel:getBossDataByKey('curHP')
    curHP = tonumber(curHP) or 0
    local percent = curHP/maxHP
    local now = math.ceil(total*percent) --当前管
    self.m_lbBloodNum:setString('x'..now)
    local idx = (now-1)%3+1
    local show_percent = (percent-math.max(0, now-1)*(1/total))/(1/total) --当前管的进度
    local blood = bloods[idx]
    if blood then
        blood:setVisible(true)
        blood = tolua.cast(blood, "cc.ClippingRectangleNode")
        local rect = blood:getClippingRegion()
        rect.width = 420 * show_percent
        blood:setClippingRegion(rect)
    end
end

function TutorialBossStage2:cellSizeForTable(tab, idx)
    return 510, 60
end

function TutorialBossStage2:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = TutorialBossBoxCell:create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function TutorialBossStage2:numberOfCellsInTableView(tab, idx)
    return #self.m_dataList
end

function TutorialBossStage2:onClickBox()
    -- 点击宝箱
    local rewardId =  self.bossModel:getBossDataByKey('attackRewardId')
    local  reward = arrayToLuaTable(GlobalData:call("getCachedRewardData", rewardId))
    if  table.isNilOrEmpty(reward) then
        GlobalData:call("shared"):call("requestRewardData", rewardId)
    end
    local view = Drequire("commonView.RewardListShowView"):create({
        rewardId = rewardId, 
        reward= reward,
    })
    PopupViewController:call("addPopupView", view)
end

function TutorialBossStage2:onClickMarch()
    -- 集结
    local marchNum = 0
	local pointId = self.bossModel:getBossDataByKey('curPoint')
    pointId = tonumber(pointId)
    local function func( marchInfo )
        if marchInfo:getProperty("ownerType") == PlayerType.PlayerSelf 
			and marchInfo:getProperty("marchType") == MarchMethodType.MethodWorldBoss
			and (marchInfo:getProperty("endPointIndex") == pointId or marchInfo:getProperty("startPointIndex") == pointId)
			then
			marchNum = marchNum + 1
            return false
        end
		return true
    end

    local handler = self:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)
    local limitMarchNum = self.bossModel:getBossDataByKey('marchNum')
    limitMarchNum = tonumber(limitMarchNum) or 1
	if marchNum >= limitMarchNum  then
		LuaController:flyHint("", "", getLang("52045106"))
		return
	end
     
    if self.control.m_innerConfig.BI then 
        if self.control.m_innerConfig.BI["GATHER"] then 
            LogController:postEventLog(self.control.m_innerConfig.BI["GATHER"])
        end 
    end 

	PopupViewController:call('removeAllPopupView')
	-- WorldController:call("openMarchDeploy", pointId, 1, 0, MarchMethodType.MethodWorldBoss)
    AllianceManager:call("openAllianceMassView",pointId)
    
  

end

function TutorialBossStage2:onClickJoin()
    -- 加入

    if self.control.m_innerConfig.BI then 
        if self.control.m_innerConfig.BI["JOIN"] then 
            LogController:postEventLog(self.control.m_innerConfig.BI["JOIN"])
        end 
    end 

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceWarView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

function TutorialBossStage2:onEnter()
    -- body
end

function TutorialBossStage2:onExit()
    -- body
end

------------宝箱cell----------
function TutorialBossBoxCell:create()
    local cell = TutorialBossBoxCell.new()
    CCBLoadFile('TutorialBossBoxCell', cell)
    cell:initView()
    return cell
end

function TutorialBossBoxCell:initView()
    self.m_lb4:setString(getLang('52567013'))
end

function TutorialBossBoxCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    -- npc列表 id pointId remainNum
    local name = CCCommonUtilsForLua:getPropByIdGroup("field_gift", info.id, "name")
    self.m_lblContent:setString(getLang('52567014', getLang(name), info.remainNum))
end

function TutorialBossBoxCell:onClickJump()
    CCCommonUtilsForLua.jumpToTarget(11, self.m_info.pointId)
end

return TutorialBossStage2