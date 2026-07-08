-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 组任务旗子

local flagTxtTbl = {{'52246989','52246990'},{'52246991','52246992'},{'52246993','52246994'},{'52246995','52246996'}}
local GiantDragonCooperationNode = class("GiantDragonCooperationNode", cc.Layer)

local STATUS_QUESTION = 1
local STATUS_FINISH = 2
local STATUS_FAIL = 3
local STATUS_INVITE = 4
local STATUS_INPROGRESS = 5
function GiantDragonCooperationNode:ctor(params, idx)
	utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonCooperationNode.ccbi",0,viewSize,true,
    {'onBtnShareTask'})
    self:initAnimAndParNode( )
    self:refreshCell(params, idx)
end

function GiantDragonCooperationNode:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

--特殊特效动画在这里添加
function GiantDragonCooperationNode:initAnimAndParNode( )
    for i = 0, 2 do
        local resName = string.format("QueueGlow_%d", i)
        local particle1 = ParticleController:call("createParticle", resName)
        if particle1 then
            self.ui.m_parNode:addChild(particle1)
            self.ui.m_parNode:setVisible(false)
        end
    end
end

function GiantDragonCooperationNode:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx

    self.m_curStatus = STATUS_QUESTION
    local lineData = info.lineData
    self.m_uid = lineData['uid'..idx]
    self.m_uinfo = lineData['uinfo'..idx]
    self.m_node = lineData['node'..idx]
    self.ui.m_sprBg:setVisible(false)
    self.ui.m_playerNode:removeAllChildren()
    local ownerUid = lineData.uid1
    local myUid = PlayerInfoController:getUid()
    local lineOwner = ownerUid == myUid
    local preUidIdx = 'uid' .. (self.m_idx - 1)
    local preUid = lineData[preUidIdx]
    local isPrePlayer = preUid == myUid
    if not table.isNilOrEmpty(self.m_uinfo) then
        local pic = self.m_uinfo.pic
        if not pic or pic == "0" then
            pic = "g044.png"
        else
            pic = pic .. ".png"
        end
        local picVer = tonumber(self.m_uinfo.picVer or 0)
        local uid = self.m_uinfo.uid
        local picfraId = self.m_uinfo.picfraId
        picfraId = picfraId or ""
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, picfraId, picVer, 90)
        self.ui.m_playerNode:addChild(headIcon)
        self.ui.m_sprBg:setVisible(true)
    else
        local sprName = self.m_node == 'QUESTION' and 'GiantDragon_unIcon.png' or 'GiantDragon_plusIcon.png'
        local picFrame = utils.getSafeSpriteFrame( sprName, "blankFrame.png" )
        if picFrame then
            self.ui.m_centerIcon:setSpriteFrame(picFrame)
        end
        self.m_curStatus = self.m_node == 'QUESTION' and STATUS_QUESTION or STATUS_INVITE
    end

    self.m_taskEndTime = nil
    self.ui.m_statusSpr:setVisible(false)
    if not string.isNilOrEmpty(self.m_node) and string.find(self.m_node, ';') then
        local nodeTbl = string.split(self.m_node, ';')
        local curTime = getTimeStamp()
        local endTime = atoi(nodeTbl[2]) / 1000
        local taskEndTimeLast = endTime - curTime
        if nodeTbl[3] == '1' or (nodeTbl[3] == '0' and taskEndTimeLast < 0) then
            self.ui.m_statusSpr:setVisible(true)
            local sprName = nodeTbl[3] == '1' and 'green_yes.png' or 'red_no.png'
            local picFrame = utils.getSafeSpriteFrame( sprName, "blankFrame.png" )
            if picFrame then
                self.ui.m_statusSpr:setSpriteFrame(picFrame)
            end
            self.m_curStatus = nodeTbl[3] == '1' and STATUS_FINISH or STATUS_FAIL
        else
            self.m_taskEndTime = endTime
            self.m_curStatus = STATUS_INPROGRESS
        end
    end
    if (self.m_curStatus == STATUS_FAIL and (lineOwner or isPrePlayer)) 
    or self.m_curStatus == STATUS_INVITE and self:getMgrIns():checkCanInvitePlayer(lineData) then
        self.ui.m_parNode:setVisible(true)
    end
end

function GiantDragonCooperationNode:onBtnShareTask(pSender, event)
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end

    local lineData = self.m_info.lineData
    local ownerUid = lineData.uid1
    local myUid = PlayerInfoController:getUid()
    local lineOwner = ownerUid == myUid
    local preUidIdx = 'uid' .. (self.m_idx - 1)
    local preUid = lineData[preUidIdx]
    local isPrePlayer = preUid == myUid
    if self.m_curStatus == STATUS_QUESTION then
        return
    elseif self.m_curStatus == STATUS_FAIL and (lineOwner or isPrePlayer) then
        if self.m_uid == myUid then
            local function cb()
                self:getMgrIns():reqRestartLine()
            end
            local param = {
                callback = cb,
                contentTxt = getLang('52247032', self:getMgrIns():getCurDataMem('restartLineTaskCost')),
            }
            local view = Drequire("game.activity.GiantDragon.GiantDragonYesNo"):create(param)
            PopupViewController:addPopupView(view)
        else
            local function cb()
                self:getMgrIns():reqRepairLine(lineData.lineUUId, self.m_uid)
            end
            local param = {
                callback = cb,
                contentTxt = getLang('52247033', self:getMgrIns():getCurDataMem('kickNodeCost')),
            }
            local view = Drequire("game.activity.GiantDragon.GiantDragonYesNo"):create(param)
            PopupViewController:addPopupView(view)
        end
    elseif self.m_curStatus == STATUS_INVITE then
        if lineData.inviteUid == myUid then
            local params = {
                nodeIndex = self.m_idx,
                lineData = lineData,
            }
            local view = Drequire("game.activity.GiantDragon.GiantDragonShare"):create(params)
            PopupViewController:addPopupView(view)
        elseif lineOwner then
            local function cb()
                self:getMgrIns():reqChangeInviter(lineData.lineUUId, self.m_idx)
            end
            local param = {
                callback = cb,
                contentTxt = getLang('52247034', self:getMgrIns():getCurDataMem('changeInviterCost')),
            }
            local view = Drequire("game.activity.GiantDragon.GiantDragonYesNo"):create(param)
            PopupViewController:addPopupView(view)
        end
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("GeneralsPopupView"), "name")
        dict:setObject(CCString:create(self.m_uid), "uid")
        LuaController:call("openPopViewInLua", dict)
        PopupViewController:call("removeLevel4PopupView")
    end
end

function GiantDragonCooperationNode:onEnter()
    self:updateTimer()
end

function GiantDragonCooperationNode:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function GiantDragonCooperationNode:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    if self.m_curStatus ~= STATUS_INPROGRESS then
        return 
    end
    local curTime = getTimeStamp()
    if not self.m_taskEndTime or self.m_taskEndTime < curTime then
        return
    end
    self.timerId = XEvtTimer:createCounterTimer(self.m_taskEndTime, function(last)
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
                self:refreshCell(self.m_info, self.m_idx)
            end
            self.ui.m_timeActTxt:setString('')
        else
            local strTmp = table.concat({getLang('52247005'), ':', format_time(last)}) 
            self.ui.m_timeActTxt:setString(strTmp)
        end
    end)
end

return GiantDragonCooperationNode
