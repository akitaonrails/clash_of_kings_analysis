---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 报名条件Cell
---------------------------------------------------------------------------------------------
local PveEntranceCell = class("PveEntranceCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEntranceCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveEntranceCell.ccbi",0,viewSize,true,{
        'onClickGo'
    })
    self.m_pveEntranceMgr = PveEntranceMgr.getInstance()
    self.m_commond = self.m_pveEntranceMgr:getEntranceCommod()
    self.m_query = self.m_pveEntranceMgr:getEntranceQuery()
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveEntranceCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    local cellType = info.cellType
    local data = self.m_query:getData()
    self.m_data = data
    -- cellType:1-->已用位置,2-->基础战斗力,3-->士兵数量,4-->祝福值
    self.ui.m_arrowRightSpr:setVisible(cellType == 1 or cellType == 4)
    self.ui.m_redDot:setVisible(false)
    self.ui.m_limitLbl:setString('')
    self.ui.m_sprLine:setVisible(info.showLine)
    self.ui.m_lblChoose:setString(getLang("101731"))
    if cellType == 1 then
        local endTime = tonumber(self.m_data.rankInvalidTime or 0) / 1000
        if data.isInRankAndNotInvalid == '1' and endTime > getTimeStamp() then
            self:updateTimer()
            self.ui.m_duihaoSpr:setVisible(true)
            self.ui.m_chahaoSpr:setVisible(false)
        else
            self.ui.m_stateInfoNod:removeAllChildren()
            local limitCond = atoi(data.nowPlayer) >= atoi(data.playerNumLimit)
            local numColor = limitCond and '<s 18><c B13131FF>' or '<s 18><c EFDCA3FF>'
            local posTxt = string.join('', numColor, data.nowPlayer)
            local txt = string.join('', '<s 18><c EFDCA3FF>', getLang('52630599', posTxt, data.playerNumLimit))
            local contentLabel = IFHyperlinkText:call("create",txt,cc.size(350,0), false, false)
            contentLabel:setAnchorPoint(ccp(0, 1))
            self.ui.m_stateInfoNod:addChild(contentLabel)
            if limitCond then
                self.ui.m_limitLbl:setString(getLang('52630600'))
            end
            self.ui.m_duihaoSpr:setVisible(not limitCond)
            self.ui.m_chahaoSpr:setVisible(limitCond)
            self.ui.m_arrowRightSpr:setVisible(false)
        end
    elseif cellType == 2 then
        self.ui.m_condLbl:setString(getLang("52630601", data.basePowerMin))
        local limitCond = atoi(data.basePowerMin) > atoi(data.basePower)
        self.ui.m_duihaoSpr:setVisible(not limitCond)
        self.ui.m_chahaoSpr:setVisible(limitCond)
    elseif cellType == 3 then
        self.ui.m_condLbl:setString(getLang("52630602", data.armyNumMin))
        local limitCond = atoi(data.armyNumMin) > atoi(data.armyNum)
        self.ui.m_duihaoSpr:setVisible(not limitCond)
        self.ui.m_chahaoSpr:setVisible(limitCond)
    elseif cellType == 4 then
        self.ui.m_condLbl:setString(getLang("52630603", data.convertPower))
        self.ui.m_duihaoSpr:setVisible(true)
        self.ui.m_chahaoSpr:setVisible(false)
        if string.isNilOrEmpty(data.convertId) then
            self.ui.m_limitLbl:setString(getLang('52630604'))
        else
            local curName = self.m_query:getCurSelectName()
            if curName then
                self.ui.m_limitLbl:setString(curName)
                self.ui.m_limitLbl:setColor(cc.c3b(108, 49, 18))
            end
        end
        local convertArr = data.convertArr
        local info = table.find(convertArr,function(cur)
            return atoi(cur.convertPower) > atoi(data.convertPower)
        end)
        self.ui.m_redDot:setVisible(not not info)
    end
end
---------------------------------------------------------------------------------------------
-- onClickGo -- 点击前往按钮
---------------------------------------------------------------------------------------------
function PveEntranceCell:onClickGo()
    local cellType = self.m_info.cellType
    if cellType == 1 then
        self.m_pveEntranceMgr:showRankView()
    elseif cellType == 4 then
        self.m_pveEntranceMgr:showSelectView()
    end
end
---------------------------------------------------------------------------------------------
-- updateTimer -- 更新倒计时
---------------------------------------------------------------------------------------------
function PveEntranceCell:updateTimer()
    self:tryCleanTimer()
    local endTime = tonumber(self.m_data.rankInvalidTime or 0) / 1000
    if self.m_data.isInRankAndNotInvalid ~= '1' or endTime < getTimeStamp() then
        return
    end
    self.timerId = XEvtTimer:createCounterTimer(endTime, function(last)
        if last > 0 then
            if not self.ui then
                local _ = self.tryCleanTimer and self:tryCleanTimer()
                return
            end
            self.ui.m_stateInfoNod:removeAllChildren()
            local timeTxt = string.join('', '<s 18><c B13131FF>', CC_SECTOA(last))
            local txt = string.join('', '<s 18><c EFDCA3FF>', getLang('52630598', timeTxt))
            local contentLabel = IFHyperlinkText:call("create",txt,cc.size(350,0), false, false)
            contentLabel:setAnchorPoint(ccp(0, 1))
            self.ui.m_stateInfoNod:addChild(contentLabel)
        else
            local _ = self.tryCleanTimer and self:tryCleanTimer()
            if not self.__sendOnce then
                self.__sendOnce = true
                gNotifierCenter:trigger(PveEntranceEvents.ON_ENTRANCE_DATA_BACK)
            end
        end
    end)
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveEntranceCell:onCleanup()
    self:tryCleanTimer()
end
---------------------------------------------------------------------------------------------
-- tryCleanTimer -- 清理定时器
---------------------------------------------------------------------------------------------
function PveEntranceCell:tryCleanTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end
return PveEntranceCell

