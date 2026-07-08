local CrossServerPayInfoView = class("CrossServerPayInfoView",
    function()
        return PopupBaseView:create()
    end
)
CrossServerPayInfoView.__index = CrossServerPayInfoView
-- functionOn pay_user_reward
function CrossServerPayInfoView:create(tbl)
    local view = CrossServerPayInfoView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    Drequire("game.activity.ActivityPage.CrossServerPayInfoView_ui"):create(view, 0)

    view.ctl = Drequire("game.activity.ActivityPage.CrossServerPayInfoController").new()
    if view:initView(tbl) then
        return view
    end
end

function CrossServerPayInfoView:initView(tbl)
    registerNodeEventHandler(self)
    
    self.ui.m_nameLabel:setString(getLang("180085"))        -- 180085=活动
    
    local frameTitle = CCLoadSprite:call("getSF", "506_xiaochou.png")

    if not frameTitle then
        frameTitle = CCLoadSprite:call("loadResource", "57084_ad1.png")
        local children = self.ui.m_downBgNode:getParent():getChildren()
        local node;
        for _, c in pairs(children) do 
            if tolua.type(c) == "cc.Sprite" then
                node = c
                break
            end
        end
        local y = node:getPositionY()
        node:setPositionY(y - 50)
        node:setSpriteFrame(frameTitle)
        node:setScaleX(0.9)
        node:setScaleY(0.6)
        -- self.ui.m_nameLabel:setColor(cc.c3b(33, 22, 33))
        self.ui.m_ext_diban:setVisible(true)
    else
        self.ui.m_ext_diban:setVisible(false)
    end


    self:refreshTableView()
    
    self.ctl:requestData()

    return true
end

function CrossServerPayInfoView:onEnter()
    XEvtTimer:on("CrossServerPayInfoView:onDataReceived", function()
        self:refreshTableView()
    end)
end

function CrossServerPayInfoView:onExit()
    XEvtTimer:off("CrossServerPayInfoView:onDataReceived")
end

-- 9461021=跨服期间充值记录
-- 9461022=充值金币总数：
-- 9461023=消耗金币总数：
-- 9461024=当前正在跨服，若本服在此期间开启单笔充值有礼，好礼连环，幸运翻牌，节日狂欢，累计充值有礼，联盟累计充值，王国累计充值或金币累计消耗送礼活动，则跨服期间进行的充值和消耗行为将获得对应全部奖励，并在您回到本服之后自动发放到您的账号
-- 9461025=时间
-- 9461026=档位
-- 9461027=金币

function CrossServerPayInfoView:refreshTableView()


    local payData = self.ctl:getPayData()

    local list = {}

    if payData and payData.userDataArray then
        for k, v in ipairs(payData.userDataArray) do
            local timeStr = getDateTime(v.payTime,"%Y-%m-%d %H:%M:%S")
            local item = {
                type = "three",
                content = {
                    timeStr,
                    v.productId,
                    v.payGold,
                }
            }
            table.insert(list, item)
        end
    end

    self.ui:setTableViewDataSource("m_contentTableView", list)

    self.ui.m_sumPayLabel:setString(tostring(payData and payData.sumPayGold or 0))
    self.ui.m_sumCostLabel:setString(tostring(payData and payData.sumCostGold or 0))
end

function CrossServerPayInfoView:onCloseBtnClick()
    PopupViewController:call("removeLastPopupView")
end

return CrossServerPayInfoView



