-- 答题活动控制类 GameKnowledgeController

local GameKnowledgeController = class("GameKnowledgeController")
local _GameKnowledgeController_ = _GameKnowledgeController_ or nil

function GameKnowledgeController.getInstance()
    if not _GameKnowledgeController_ then
        _GameKnowledgeController_ = GameKnowledgeController.new()
    end
    return _GameKnowledgeController_
end

function GameKnowledgeController:ctor()
    self.boxRewardData = {}
    self.curPro = 0 -- 当前积分
    self.maxPro = 0 -- 最高积分
end

function GameKnowledgeController:purge()
    self.boxRewardData = nil
end

function GameKnowledgeController:initEditBox(editNode, inputType, inputLen)
    editNode:removeAllChildren()
	--输入框
	local editSize = editNode:getContentSize()
	local sprite9 = CCLoadSprite:call("createScale9Sprite", "GK_study_words_bg.png")
    local editBox = CCEditBox:create(editSize, sprite9)
    if inputType == 1 then -- 数字
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    elseif inputType == 2 then -- 邮箱
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_EMAILADDR)
    else
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    end
    editBox:setFontColor(cc.c3b(0, 0, 0))
	editBox:setPlaceHolder(getLang("52101091"))
	editBox:setMaxLength(inputLen)
	editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	editBox:setFontSize(20)
	editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
	editNode:addChild(editBox)

	local function editCB(strEventName,pSender)
		if tostring(pSender) == "began" then
			-- self.m_editOpen = true
		elseif tostring(pSender) == "ended" then
			
		elseif tostring(pSender) == "return" then
			
        elseif tostring(pSender) == "changed" then
            
            -- 输入内容改变时调用
            editBox:setFontColor(cc.c3b(0, 0, 0))
            editBox:setText(editBox:getText())
		end
	end
    editBox:registerScriptEditBoxHandler(editCB) 
    return editBox
end

function GameKnowledgeController:setBoxRewardData(rewardList)
    local data = {}
    self.maxPro = atoi(rewardList[#rewardList].score)
    -- state 0,不可领，灰色；1,已领取；2,可领取，金色
    -- hasGet 0积分不足 1 积分够了没有领取 2 领取过了
    for k, v in ipairs(rewardList or {}) do
		if v.hasGet == "1" then
            v.state = "2"
        elseif v.hasGet == "2" then
            v.state = "1"
        else
            v.state = "0"
		end
		data[#data+1] = {reward=v.rewardId, state=v.state, target=atoi(v.score), rewardIndex=k, curPro=self.curPro, maxPro=self.maxPro}
	end

	local function sortfunc(a,b)
		return tonumber(a.target) < tonumber(b.target) 
	end

	local this = self
	if data and #(data) > 0 then
		table.sort(data, sortfunc)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			data[i].getRewardFunc = function()
				utils.requestServer('study_plan.reward', 
					{{"score", CCInteger:create(atoi(data[i].target))}}, nil, function ( tbl )
							-- dump(tbl, "study_plan.reward", 10)
							if tbl.rewardArray then
								local allRewards = {}
								for k, v in pairs(tbl.rewardArray) do
									allRewards[#allRewards + 1] = v
								end
								createTableFlyReward(allRewards)
							end

							if tbl.palyerBoxInfo then
                                this:setBoxRewardData(tbl.palyerBoxInfo)
                                postNotification("MsgGameKnowledgeCreateScoreRewardView")
							end
					end )
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
    end
    
    self.boxRewardData = data
end

return GameKnowledgeController
