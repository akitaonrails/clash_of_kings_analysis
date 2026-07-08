-- @Author: yanwei
-- @Date: 2022-09-06 16:07:32
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-09-06 16:07:32
-- 世界boss血条
local WorldBossBlood = class("WorldBossBlood", cc.Node)

function WorldBossBlood:create(params)
    local view = WorldBossBlood.new()
    local ccb = params.ccb or 'WorldBossBlood'
    CCBLoadFile(ccb, view)
    view:initView(params)
    return view
end

function WorldBossBlood:initView(params)
    self.m_hpNum = params.hpNum or 3 --血条总数
    self.m_loopNum = params.loopNum or 3 --血条循环显示条数
    self.m_hpWidth = params.hpWidth or 406 --血条长度
end

--设置血条的百分比
function WorldBossBlood:setProgress(percent)
    for i = 1, self.m_loopNum do
        self['m_clipBlood'..i]:setVisible(false)
    end
    local onePercent = 1/self.m_hpNum --每条的百分比
    local curPer = percent%onePercent --当前条的进度
    curPer = curPer/onePercent
    local ext = curPer>0 and 1 or 0
    local curIdx = math.floor(percent/onePercent)+ext--当前显示第几条
    curIdx = math.max(1, curIdx)
    self.m_lbBloodNum:setString('x'..curIdx)
    local idx = (curIdx-1)%self.m_loopNum+1
    local blood = self['m_clipBlood'..idx]
    if blood then
        blood:setVisible(true)
        blood = tolua.cast(blood, "cc.ClippingRectangleNode")
        local rect = blood:getClippingRegion()
        rect.width = self.m_hpWidth * curPer
        blood:setClippingRegion(rect)
    end
    --底条
    if curIdx>1 then
        curIdx = curIdx-1
        idx = (curIdx-1)%self.m_loopNum+1
        blood = self['m_clipBlood'..idx]
        if blood then
            blood:setVisible(true)
        end
    end
end

return WorldBossBlood