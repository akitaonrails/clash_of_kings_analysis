--升级阵法界面
local ArmyTypePic={
    [1]="aormation_soldier_1.png",
    [2]="aormation_soldier_2.png",
    [3]="aormation_soldier_3.png",
    [4]="aormation_soldier_4.png",
    [5]="aormation_soldier_5.png",
    [6]="aormation_soldier_6.png",
    [7]="aormation_soldier_8.png",
    [8]="aormation_soldier_7.png",
}
local SPE_BUILD_FLAG = 9990001

local TacticalDepLvUpView = class("TacticalDepLvUpView",function ( )
    return PopupBaseView:create()
end)
local TYPE_AORMATION = 36
--type 0:普通界面 1:正在升级界面
function TacticalDepLvUpView:create(itemId,type)
    local view = TacticalDepLvUpView.new()
    Drequire("game.TacticalDeploy.TacticalDepLvUpView_ui"):create(view)
    if view:initView(itemId,type) then
        return view
    end
end

function TacticalDepLvUpView:initView( itemId ,type)
    self.m_itemId = itemId
    dump(itemId,"hxq itemId is ")
    self.ui.m_goldBtn:setEnabled(false)
    self.ui.m_learnBtn:setEnabled(false)
    self.m_type = type or 0
    -- self.ui.m_goldLabel:setString(getLang("4200154"))--立即升级
    -- self.ui.m_learnLabel:setString(getLang("169836"))--升级
    self.lock = false
    self.ui.m_sprLvUp:setVisible(false) 
    self.ctl = TacticalDepController.getInstance()
    self:initInfo() 
    return true
end

function TacticalDepLvUpView:onClickBack( )
    PopupViewController:call("removePopupView", self)
end

--读取信息
function TacticalDepLvUpView:initInfo()       
    local info = self.ctl.TacticalPropInfo[self.m_itemId]
    self.name = info.arms_name
    self.ui.m_name:setString(getLang(self.name))
    self.science_name = info.science_name
    self.ui.m_titleLabel:setString(getLang(self.science_name))
    self.desc = info.description
    self.effect_name = info.effect_name
    self.effect_value = info.effect_value
    self.maxLv = tonumber(info.max_level)
    self.level = tonumber(info.level)
    self.aormationId = info.Aormation_id
    self.armyType = tonumber(info.arms)
    self:changeSoldireSpr()
    --请求升级条件
    local next_level = self.level+1
    if next_level > self.maxLv then
        next_level = self.maxLv
        self.lock = true
        self.ui.m_labelLimit:setString(getLang("101752"))--101752=已达到最大等级
        self.ui.m_learnLabel:setString(getLang("221094"))--221094=已满级
        self.ui.m_goldBtnNode:setVisible(false)
        self.ui.m_learnBtnNode:setPositionX(0)
        self.ui.m_timeNode:setVisible(false)
    end
    

    self.next_key = self.aormationId.."_"..self.armyType.."_"..next_level
    self.ctl:sendLearnItemCondition(self.aormationId,self.armyType,next_level)

    --正在进行
    if self.m_type == 1 then
        local cur_size = self.ui.m_propTbl:getViewSize()
        self.ui.m_propTbl:setViewSize(cc.size(cur_size.width,cur_size.height+200))
        self.ui.m_propTbl:setPositionY(self.ui.m_propTbl:getPositionY()-210)
        self.ui.m_limitNode:setVisible(false)
        self.ui.m_learnLabel:setString(getLang("176016"))--加速
        self.ui.m_goldBtnNode:setVisible(false)
        self.ui.m_cancelNode:setVisible(true)
        self:showLvParticleByType(0)
    else
        self.ui.m_limitNode:setVisible(true)
        self.ui.m_learnLabel:setString(getLang("169836"))--升级
        if self.level < self.maxLv then
            self.ui.m_goldBtnNode:setVisible(true)
        end
        self.ui.m_cancelNode:setVisible(false)
    end
    
    self.ui.m_labelLevel:setString(getLang("4200012")..self.level) 
    self:setPropTblInfo()
end

--属性信息
function TacticalDepLvUpView:setPropTblInfo()
    local next_level = self.level + 1           
    if self.level == self.maxLv then          
       next_level = self.level        
    end
    self.DataTbl = {}
    local next_key = self.aormationId.."_"..self.armyType.."_"..next_level
    local next_info = self.ctl.TacticalPropInfo[next_key]
    local effect_value = next_info.effect_value
    local effect_color = next_info.color

    local max_key = self.aormationId.."_"..self.armyType.."_"..self.maxLv
    local max_info = self.ctl.TacticalPropInfo[max_key]
    local max_values = max_info.effect_value

    local eff_names = string.split(self.effect_name,"|")
    local eff_values = string.split(self.effect_value,"|")
    local eff_next_values = string.split(effect_value,"|")
    local eff_colors = string.split(effect_color,"|")
    local max_eff_val = string.split(max_values,"|")   
    for i=1,#eff_names do
        self.DataTbl[#self.DataTbl+1] = {name = eff_names[i],value = eff_values[i],nextValue=eff_next_values[i],max_value = max_eff_val[i],color = eff_colors[i]}
    end
    self.ui:setTableViewDataSource("m_propTbl",self.DataTbl)
end

--升级要求
function TacticalDepLvUpView:setLimitInfo()     
    local function checkCanLvUp( )
        local now = getTimeStamp()
        local res = ""
        for k,v in pairs(self.ctl.TacticalActData or {}) do
            local propData = v.propInfo or {}      
            for armyType,value in pairs(propData) do
                local endTime = tonumber(value.finishTime) or -1
                if endTime/1000 > now then
                    res = v.id.."_"..armyType.."_"..value.level
                    break
                end
            end
        end 
        return res
    end
    local info = self.ctl.TacticalPropInfo[self.next_key]
    if info then
        -- dump(info,"hxq info is ")
        local costTbl = {}
        local power
        if self.level == self.maxLv then        
            power = info.power
        else
            power = info.prePower
        end
        self.ui.m_labelPower:setString(power)
        

        --当前有其他技能正在升级
        local upgradingId = checkCanLvUp()
        if upgradingId ~= "" and upgradingId ~= self.m_itemId then
            table.insert(costTbl, {type = 4,itemId = upgradingId,cost=0,parent=self})
        end

        local costStr = info.researchNeed or ""--道具消耗
        if info.upLevelCondition ~= "" then
            local upLevelCondition = string.split(info.upLevelCondition,";") --前置条件
            for i=1,#upLevelCondition do
                table.insert(costTbl, {type = 2,itemId = upLevelCondition[i],cost=0,parent=self})
            end
        end
        if costStr ~= "" then
            local needCost = string.split(costStr,"|")        
            for k,v in pairs(needCost) do
                local tmpTbl = string.split(v,";")
                local itemId = tmpTbl[1]
                local cost = tmpTbl[2]
                local type = 0
                if tonumber(itemId) > 34 then
                    type = 1
                end
                table.insert( costTbl, {type = type,cost = cost,itemId = itemId,parent=self})
            end
        end
        if self.level < self.maxLv then       
            self.ui:setTableViewDataSource("m_limitTbl",costTbl)        
        end
        self.needTime = info.timeResearch or 0
        local tempGold = CCCommonUtilsForLua:call("getGoldByTime", self.needTime, TYPE_AORMATION)
        if self.m_type ~= 1 then
            self.ui.m_needTime:setString(CC_SECTOA(self.needTime))
        end
        self.ui.m_needGold:setString(tempGold)

        if self.lock and self.m_type == 0 then
            self.ui.m_goldBtn:setEnabled(false)
            self.ui.m_learnBtn:setEnabled(false)            
        else
            self.ui.m_goldBtn:setEnabled(true)
            self.ui.m_learnBtn:setEnabled(true)
        end        
    end    
end

function TacticalDepLvUpView:onEnter()
    -- self:showLvParticleByType(1)
    registerScriptObserver(self,self.refreshView,"TacticalDepLvUpView.refreshView")
    registerScriptObserver(self,self.setLimitInfo,"TacticalDepLvUpView.setLimitInfo")
    registerScriptObserver(self,self.onClickBack,"TacticalDepLvUpView.closeView")
    registerScriptObserver(self,self.sendCommandCB,"useMultySpeed_Tactical")
    if self.entery ~= nil then
        self.entery = nil
    end    
    if self.m_type == 1 then
        self.ui.m_needTime:setColor(cc.c3b(245,0,0))
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateTime(dt)
        end, 1, false))
    end     
end

function TacticalDepLvUpView:onExit()
    unregisterScriptObserver(self,"TacticalDepLvUpView.refreshView")
    unregisterScriptObserver(self,"TacticalDepLvUpView.setLimitInfo")
    unregisterScriptObserver(self,"TacticalDepLvUpView.closeView")
    unregisterScriptObserver(self,"useMultySpeed_Tactical")
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end    
end

function TacticalDepLvUpView:refreshView()
    local aormationInfo = self.ctl.TacticalActData[self.aormationId]
    local level = aormationInfo.propInfo[self.armyType].level

    local function delayUpdateInfo()
        self.m_type = 0
        if level ~= self.level then  
            self:showLvParticleByType(1)
        end
        self.lock = false
        self.m_itemId = self.aormationId.."_"..self.armyType.."_"..level
        self:initInfo()
    end

    if level ~= self.level then              
        CCSafeNotificationCenter:postNotification("TacticalDepLvUpCell.showParticle")
        self.ui.m_particleNode2:stopAllActions()
        local delay = cc.DelayTime:create(0.65)
        local func = cc.CallFunc:create(delayUpdateInfo)
        local seq = cc.Sequence:create(delay,func)
        self.ui.m_particleNode2:runAction(seq)
    else
        delayUpdateInfo()
    end        
end
--阵法训练物资
function TacticalDepLvUpView:updateTime(dt)
    local now = getWorldTime()
    local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_AORMATION)
    if qid == QID_MAX then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil        
    else       
        local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
        local qInfo = allQueuesInfo[qid]
        if qInfo then
            local finishTime = qInfo:getProperty("finishTime")
            local lessTime = finishTime - now
            if lessTime >= 0 then
                self.ui.m_needTime:setString(CC_SECTOA(lessTime))
                local gold = CCCommonUtilsForLua:call('getGoldByTime', lessTime)
                self.ui.m_queueGold:setString(gold)        
            end
        end
    end
end

--普通升级/加速
function TacticalDepLvUpView:onClickLearn()
    self.ui.m_learnBtn:setEnabled(false)
    if self.m_type == 0 then
        -- 加速道具 批量使用
		if isUseMultySpeedOpen(8, self.needTime) then
            local multySpeedType = 8
            local view = Drequire("game.CommonPopup.UseMultySpeedView"):create(tostring(multySpeedType), tostring(self.needTime))
            PopupViewController:addPopupView(view)
            return
        end
        self.ctl:sendLearnItemById(self.aormationId,self.armyType)
        CCSafeNotificationCenter:postNotification("TacticalDepLvUpView.closeView")
        CCSafeNotificationCenter:postNotification("TacticalDepUnLockView.learnAormation",CCInteger:create(self.armyType))        
    else
        -- --道具加速界面
        local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_AORMATION)        
        if qid ~= QID_MAX then
            if CCCommonUtilsForLua:isFunOpenByKey("speedup_UI") then--【Awen】新加速
                local view = Drequire("game.speedup.UseSpeedUpView").create(ItemSpdMenu.ItemSpdMenu_Tactical, SPE_BUILD_FLAG, qid)
                PopupViewController:call("addPopupInView", view)
            else
                local view = UseSpeedToolView:call("create", ItemSpdMenu.ItemSpdMenu_Tactical, SPE_BUILD_FLAG, qid)
                PopupViewController:call("addPopupInView", view)
            end
        end
        CCSafeNotificationCenter:postNotification("TacticalDepLvUpView.closeView")
    end 
end

--一键升级
function TacticalDepLvUpView:onClickGold()
    self.ui.m_goldBtn:setEnabled(false)   
    if self.m_type == 0 then
        self.ctl:sendUseGoldLearnItem(self.aormationId,self.armyType)
        CCSafeNotificationCenter:postNotification("TacticalDepUnLockView.learnAormation",CCInteger:create(self.armyType))   
    end    
end

--队列加速
--queue.ccd
function TacticalDepLvUpView:onClickCancel()    
    local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_AORMATION)
    local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
    local qInfo = allQueuesInfo[qid]
    if qid ~= QID_MAX and qInfo ~= nil then
        local timeLeft = qInfo:getProperty("finishTime") - getWorldTime()
        local gold = CCCommonUtilsForLua:call('getGoldByTime', timeLeft)
        local function confirm()
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            if playerInfo:getProperty("gold") < gold then
                YesNoDialog:call('gotoPayTips')
                return
            end
            QueueController:call("startCCDQueue", qInfo:getProperty('qid'), "", false, gold, "", 1)
        end
        YesNoDialog:call("showButtonAndGold", getLang("102283"), cc.CallFunc:create(confirm), getLang("101274"), gold)
    end
end

--详情
function TacticalDepLvUpView:onClickShowMore()
    local view = Drequire("game.TacticalDeploy.TacticalDepPreView"):create(self.aormationId,self.armyType, self.level)
    PopupViewController:addPopupView(view)
end

function TacticalDepLvUpView:changeSoldireSpr()
    self.ui.m_picNode:removeAllChildren()
    local picName = ArmyTypePic[self.armyType]
    local sprite = CCLoadSprite:createSprite(picName)
    self.ui.m_picNode:addChild(sprite)
end

--使用加速道具一键加速
function TacticalDepLvUpView:sendCommandCB(Ref)
    local tbl = dictToLuaTable(Ref)
	if nil ~= tbl and tbl.multySpeedType then
		local multySpeedType = tbl.multySpeedType
		if tonumber(multySpeedType) == 1 then
            local tempGoodsStr = ""
            if tbl.tempGoodsStr then
                tempGoodsStr = tbl.tempGoodsStr
            end
            self.ctl:sendUseGoldLearnItem(self.aormationId,self.armyType,1,tempGoodsStr)
            
        else
            self.ctl:sendLearnItemById(self.aormationId,self.armyType)         
            CCSafeNotificationCenter:postNotification("TacticalDepLvUpView.closeView")
        end
    end    
    CCSafeNotificationCenter:postNotification("TacticalDepUnLockView.learnAormation",CCInteger:create(self.armyType))
end

--type:0升级中，呼吸灯   1:升级完成，闪光
function TacticalDepLvUpView:showLvParticleByType(type)
    self.ui.m_particleNode1:removeAllChildren()
    self.ui.m_sprLvUp:stopAllActions()
    self.ui.m_sprLvUp:setVisible(false)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    if type == 1 then
        for index = 1,8 do
            local particle = ParticleController:call("createParticleForLua", plistPath..'fangzhenlp_'..index)
            if particle then
                self.ui.m_particleNode1:addChild(particle)
            end
        end
        self.ui.m_sprLvUp:setVisible(true)
        local fade_in = cc.FadeIn:create(0.5)
        local fade_out = cc.FadeOut:create(0.5)
        local seq = cc.Sequence:create(fade_in,fade_out)
        self.ui.m_sprLvUp:runAction(seq)
    elseif type == 0 then
        self.ui.m_sprLvUp:setVisible(true)
        local fade_in = cc.FadeIn:create(1.0)
        local fade_out = cc.FadeOut:create(1.0)
        local seq = cc.Sequence:create(fade_in,fade_out)
        local rep = cc.RepeatForever:create(seq)
        self.ui.m_sprLvUp:runAction(rep)
    end
end

return TacticalDepLvUpView