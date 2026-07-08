-- @Author:fenghaibin 
-- @Date: 2020-11-05
-- @Description: 幸运抽奖礼包Cell

local LuckyDrawSkinCell = class("LuckyDrawSkinCell", cc.TableViewCell)
local iconCellWidth = 70
function LuckyDrawSkinCell:create()
    local cell = LuckyDrawSkinCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"LuckyDrawSkinCell.ccbi",0,nil,true,
    {'onClickBtnGet'})
    if cell:initCell() then
    	return cell
    end
end

function LuckyDrawSkinCell:initCell()
    self.btnTxtTbl = { '9461507', '9461508', '180015' }
    self.ui.m_labelNext:setString(getLang('9461505'))
    self.m_contentSize = self:getContentSize()
    return true
end

function LuckyDrawSkinCell:onCleanup( )
    if self.selectEvent then
        self.selectEvent:remove(self.onTableMove ,self)
        self.selectEvent = nil
    end
end

function LuckyDrawSkinCell:onExit()
    self.ui.m_labelTimeNode:setVisible(false)
    self:tryCleanEntry()
end

function LuckyDrawSkinCell:tryCleanEntry()
    if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
end

function LuckyDrawSkinCell:refreshCell( itemData, idx )
    if table.isNilOrEmpty(itemData) then
        self.ui.m_rootNode:setVisible(false)
        return
    end
    if not self.selectEvent then
        self.selectEvent = itemData.selectEvent
        self.selectEvent:add(self.onTableMove ,self)
    end
    self.m_idx = idx
    self.ctl = itemData.ctl
    self.m_itemData = itemData

    self.ui.m_rootNode:setVisible(true)
    self.ui.m_labelTimeNode:setVisible(false)
    self.ui.m_tipNode:setVisible(false)
    self.ui.m_btnGet:setEnabled(false) 
    self.ui.m_btnGet:setVisible(false)

    -- 皮肤设置
    self.ui.m_skinNode:removeAllChildren()
    local strSkin = itemData.skinData
    if not string.isNilOrEmpty(strSkin) then
        local castleName, tmpPosX, tmpPosY, tmpScale = unpack(string.split(strSkin,';'))
        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(castleName)
        avatarShow:setPosition(cc.p(atoi(tmpPosX), atoi(tmpPosY)))
        avatarShow:setScale(atoi(tmpScale))
        self.ui.m_skinNode:addChild(avatarShow)
    end

    -- cell状态显示
    local curTime = getTimeStamp()
    local openTime = atoi(itemData.openTime) / 1000
    self:tryCleanEntry()
    if itemData.isFirstTime then
        local lastTime = openTime - getTimeStamp()
        if lastTime > 0 then
            self.ui.m_labelTimeNode:setVisible(true)
            local timeTxt = table.concat({getLang('9461504'), ': ', format_time(lastTime)})
            self.ui.m_labelTime:setString(timeTxt)
        else
            self.ui.m_btnGet:setEnabled(false) 
            self.ui.m_btnGet:setVisible(true)
            local btnTxtId = self.btnTxtTbl[atoi(itemData.userState) + 1]
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang(btnTxtId))
            local winTxtId = itemData.userState == '0' and '176370' or '176371'
            self.ui.m_winningTxt:setString(getLang(winTxtId))
            self.ui.m_tipNode:setVisible(true)
            if itemData.userState == '1' then
                self.ui.m_btnGet:setEnabled(true) 
            end
        end
    elseif curTime < openTime then
        local openRound = self.ctl:getCurRound()
        local round = atoi(itemData.round) + 1
        if openRound ~= round then
            self.ui.m_btnGet:setEnabled(false)
            self.ui.m_btnGet:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('9461506'))
        else 
            self.ui.m_labelTimeNode:setVisible(true)
            self.m_entryId = self:getScheduler():scheduleScriptFunc(function() 
                local lastTime = openTime - getTimeStamp()
                if lastTime > 0 then
                    local timeTxt = table.concat({getLang('9461504'), ': ', format_time(lastTime)})
                    self.ui.m_labelTime:setString(timeTxt)
                    self.m_getDataRefresh = nil
                elseif not self.m_getDataRefresh then
                    self.ui.m_labelTimeNode:setVisible(false)
                    self.m_getDataRefresh = true
                    self:checkUpdate()
                    self:tryCleanEntry()
                end
            end, 0, false)
        end
    elseif string.isNilOrEmpty(itemData.lotteryNumber) then
        if not self.m_reTryGetData then
            self.m_reTryGetData = true
            self:checkUpdate()
        end
    else
        -- userState(int)  玩家本轮奖励状态 0未中奖，1未领奖, 2已领奖
        self.ui.m_btnGet:setVisible(true)
        local btnTxtId = self.btnTxtTbl[atoi(itemData.userState) + 1]
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang(btnTxtId))
        local winTxtId = itemData.userState == '0' and '176370' or '176371'
        self.ui.m_winningTxt:setString(getLang(winTxtId))
        self.ui.m_tipNode:setVisible(true)
        if itemData.userState == '1' then
            self.ui.m_btnGet:setEnabled(true) 
        end
    end
end

function LuckyDrawSkinCell:checkUpdate()
    if string.isNilOrEmpty(self.m_itemData.lotteryNumber) then
        self:runAction(utils.getDelayAction( 5, function (  )
            self.ctl:reqData()
        end ))
    end
end

function LuckyDrawSkinCell:onClickBtnGet(pSender)
    self.ui.m_btnGet:setEnabled(false)
    local round = self.m_itemData.round
    self.ctl:reqGetFestivalReward(round)
end

function LuckyDrawSkinCell:onTableMove( tbl )
    local curX = tbl.x
    local centerPosX = -self.m_contentSize.width * (self.m_idx - 1)
    local scale = math.abs(0.75 * math.abs(centerPosX - curX) / self.m_contentSize.width - 1)
    self.ui.m_rootNode:setScale(scale)
end

return LuckyDrawSkinCell