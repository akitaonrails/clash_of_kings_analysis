local Utils = Drequire('game.formationTrain.utils.Utils')

local KingdomMilepostStageCell = class("KingdomMilepostStageCell", function (  )
	return cc.Layer:create()
end)

function KingdomMilepostStageCell:create(info)
	local view = KingdomMilepostStageCell.new()
	Drequire("game.KingdomMilepost.view.KingdomMilepostStageCell_ui"):create(view, 0)
	-- view:refreshCell(info)
    view:initView()
    view:register()
	return view
end

function KingdomMilepostStageCell:initView()
    self.ui.m_btnLabel:setString(getLang("104953"))
    self.ui.m_rewardTips:setString(getLang("683912"))
    self.ui.m_stateLabel:setString(getLang("107519")) --107519=任务完成
end
--[[
    当前界面所用的ui 数据结构 该结构主要描述一个阶段的状态
    KingdomMilepostStageCellData
    {
        stages = { 阶段
            id = "dasfsd"
            stage = "1"
            rewardid="45035622"
            name="683952"
            desc="683972"
            subTask = { 包含的任务数组
                {},{
                    id="53132102"
                    task_type="1"
                    task_para="1000"
                    task_num="100"
                    count_type="1"
                    total_star="2"
                    rewardid="45035621"
                    gotype="2"
                    gotype_para="13"
                    des="683953"
                    fix_mum="0" 
                    type="1"
                    story_des="683954" 
                    order="3" 
                    show_type="1" 1表示小，2大
                    icon
                }
            }
        }
    }
]]
function KingdomMilepostStageCell:refreshCell(info)
    self.data = info

    local picSF = utils.getSafeSprite( self.data.pic..".png", "wangguorenwu_banner.png" )
    self.ui.m_pic:removeAllChildren()
    self.ui.m_pic:addChild( picSF )

    if self.data.status == 0 then 
        CCCommonUtilsForLua:call("setSpriteGray", picSF, true)
    end

    self.ui.m_kingdomNameLabel:setString(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId"))

    self.ui.m_stageNum:setSpriteFrame(CCLoadSprite:call("loadResource", "wangguorenwu_"..self.data.stage..".png"))
    self.ui.m_title:setString(getLang( self.data.name ))
    self.ui.m_des:setString(getLang( self.data.desc ))

    self.ui.m_imgHead:setVisible(true)
    self.ui.m_headAnimNode:removeAllChildren()
    ---如果当前阶段完成，播放动画
    if self.data.status == 2 then 

        self.ui.m_imgHead:setVisible(false)
        local spine = Utils.createSpineLocal("Spine/Dungeon/kingdom_bar3", "animation", "Dungeon_face/sk_kingdom_bar3")
        if spine then 
            dump(spine)
            self.ui.m_headAnimNode:addChild(spine)
            -- spine:setAnimation(0, "animation", true)
        end
       
        --结束状态
        self.ui.m_timeTag:setVisible(false)
        self.ui.m_timeLabel:setVisible(false)
        self.ui.m_startGroup:setVisible(true)
        self.ui.m_stateLabel:setVisible(true)
        self.ui.m_lockLabel:setVisible(false)

        -- 阶段的星星数
        for index = 2, 1,-1 do
            self.ui["m_star"..tostring(index)]:setVisible( index <= self.data.starNum )
        end
    elseif self.data.status == 1 then
        --进行中状态
        self.ui.m_timeTag:setVisible(true)
        self.ui.m_timeLabel:setVisible(true)
        self.ui.m_startGroup:setVisible(false)
        self.ui.m_stateLabel:setVisible(false)
        self.ui.m_lockLabel:setVisible(false)
        --文本倒计时
        self.entry = scheduleLuaScriptFunc(self, self.updateTime)
        self.ui.m_timeLabel:setString(CC_SECTOA(self.data.leftTime))
    else
        --未开启
        self.ui.m_timeTag:setVisible(false)
        self.ui.m_timeLabel:setVisible(false)
        self.ui.m_startGroup:setVisible(false)
        self.ui.m_stateLabel:setVisible(false)
        self.ui.m_lockLabel:setVisible(true)
    end

    --阶段奖励
    self:justUpdateRewardIcon()

    for _, sts in pairs(self.data.subTask) do
        for _, st in pairs(sts) do
            st.stageStatus = self.data.status
        end
    end

    --刷新任务列表
    self.ui:setTableViewDataSource("m_taskList", self.data.subTask )
end

function KingdomMilepostStageCell:onEnter()
    if self.data ~= nil then 
        self:refreshCell(self.data)
    end
end

function KingdomMilepostStageCell:onExit()
    if self.entry ~= nil then 
        unscheduleLuaScriptFunc(self.entry)
    end
end

function KingdomMilepostStageCell:updateTime()
    if self.data == nil then 
        if self.entry ~= nil then 
            unscheduleLuaScriptFunc(self.entry)
        end
        return
    end

    if self.data.leftTime <= 0 then 
        -- 任务结束了
        if self.entry ~= nil then 
            unscheduleLuaScriptFunc(self.entry)
        end
        
        self.ui.m_timeTag:setVisible(false)
        self.ui.m_timeLabel:setVisible(false)
        self.ui.m_startGroup:setVisible(true)
        self.ui.m_stateLabel:setVisible(true)
        self.ui.m_lockLabel:setVisible(false)
    end

    self.ui.m_timeLabel:setString(CC_SECTOA(self.data.leftTime))
    self.data.leftTime = self.data.leftTime - 1
end

function KingdomMilepostStageCell:getStage()
    return self.data.stage
end

function KingdomMilepostStageCell:SetRewardGetted()
    if self.rewardIcons~=nil then 
        for _, v in pairs(self.rewardIcons) do
            v:SetGetted(true)
            v:ShowRedPoint(false)
        end
    end
end
--更新奖励图标
function KingdomMilepostStageCell:justUpdateRewardIcon()
    local  rewards = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.data.rewardid))
    if  table.isNilOrEmpty(rewards) then
        GlobalData:call("shared"):call("requestRewardData", self.data.rewardid)
    end
    
    self.rewardIcons = {}
    local icon = Drequire("game.KingdomMilepost.view.KingdomMilepostRewardCell"):create()
    icon:refreshCell(rewards[1],0)
    icon:setAnchorPoint(0.5,0.5)
    icon:SetGetted(self.data.rewardStatus==2)
    icon:ShowRedPoint(self.data.rewardStatus==1 and self.data.status ~= 0)
    self.ui.m_rewardList:removeAllChildren()
    self.ui.m_rewardList:addChild(icon)
    table.insert(self.rewardIcons, icon)
end

function KingdomMilepostStageCell:onRewardGroupClick()
    KingdomMilepostController.getInstance():showStageReward(self.data.stage)
end

function KingdomMilepostStageCell:register()
    -- registerScriptObserver(self, self.justUpdateRewardIcon, MSG_GET_REWARD_DETAIL_BACK)
end

function KingdomMilepostStageCell:unregister()
    -- unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function KingdomMilepostStageCell:onGainClick()
    KingdomMilepostController.getInstance():showGainPanel(self.data.stage)
end

return KingdomMilepostStageCell