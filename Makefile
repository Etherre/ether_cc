# ethcc 自举编译器 - Makefile
V0_SRC = stage1/ethcc_v0.c
V0_EXE = build/ethcc_v0
BUILD_DIR = build
STAGE2_DIR = stage2
EXAMPLES_DIR = examples

# 默认目标：编译 ethcc_v0 和最新 v1
.PHONY: all
all: $(V0_EXE) v1-step11

# 编译 ethcc_v0（C 编写的引导编译器）
$(V0_EXE): $(V0_SRC)
	@mkdir -p $(BUILD_DIR)
	gcc -o $@ $<

# v1 各步骤编译目标
.PHONY: v1-step7 v1-step8 v1-step9 v1-step10 v1-step11
v1-step7: $(V0_EXE)
	$(V0_EXE) $(STAGE2_DIR)/ethcc_v1_step7.ec -o $(BUILD_DIR)/ethcc_v1_step7

v1-step8: $(V0_EXE)
	$(V0_EXE) $(STAGE2_DIR)/ethcc_v1_step8.ec -o $(BUILD_DIR)/ethcc_v1_step8

v1-step9: $(V0_EXE)
	$(V0_EXE) $(STAGE2_DIR)/ethcc_v1_step9.ec -o $(BUILD_DIR)/ethcc_v1_step9

v1-step10: $(V0_EXE)
	$(V0_EXE) $(STAGE2_DIR)/ethcc_v1_step10.ec -o $(BUILD_DIR)/ethcc_v1_step10

v1-step11: $(V0_EXE)
	$(V0_EXE) $(STAGE2_DIR)/ethcc_v1_step11.ec -o $(BUILD_DIR)/ethcc_v1_step11

# 运行所有示例测试
.PHONY: test-examples
test-examples: $(V0_EXE)
	@echo "=== hello.ec ==="
	$(V0_EXE) $(EXAMPLES_DIR)/hello.ec -o $(BUILD_DIR)/test_hello
	$(BUILD_DIR)/test_hello
	@echo "=== math.ec ==="
	$(V0_EXE) $(EXAMPLES_DIR)/math.ec -o $(BUILD_DIR)/test_math
	$(BUILD_DIR)/test_math
	@echo "=== recursion.ec ==="
	$(V0_EXE) $(EXAMPLES_DIR)/recursion.ec -o $(BUILD_DIR)/test_recur
	$(BUILD_DIR)/test_recur
	@echo "=== while_test.ec ==="
	$(V0_EXE) $(EXAMPLES_DIR)/while_test.ec -o $(BUILD_DIR)/test_while
	$(BUILD_DIR)/test_while
	@echo "=== simple_if.ec ==="
	$(V0_EXE) $(EXAMPLES_DIR)/simple_if.ec -o $(BUILD_DIR)/test_if
	$(BUILD_DIR)/test_if
	@echo "=== new_features.ec ==="
	$(V0_EXE) $(EXAMPLES_DIR)/new_features.ec -o $(BUILD_DIR)/test_new
	$(BUILD_DIR)/test_new

# 运行 v1 各步骤测试
.PHONY: test-v1
test-v1: v1-step7 v1-step8 v1-step9 v1-step10 v1-step11
	@echo "=== v1 step7 ==="
	$(BUILD_DIR)/ethcc_v1_step7
	@echo "=== v1 step8 ==="
	$(BUILD_DIR)/ethcc_v1_step8
	@echo "=== v1 step9 ==="
	$(BUILD_DIR)/ethcc_v1_step9
	@echo "=== v1 step10 ==="
	$(BUILD_DIR)/ethcc_v1_step10
	@echo "=== v1 step11 ==="
	$(BUILD_DIR)/ethcc_v1_step11

# 使用 v1-step11 编译示例（通过 stdin 传入源文件）
.PHONY: test-v1-compile
test-v1-compile: v1-step11
	@echo "=== v1 compiling hello.ec ==="
	$(BUILD_DIR)/ethcc_v1_step11 < $(EXAMPLES_DIR)/hello.ec 2>/dev/null | head -n -1 > /tmp/ethcc_test_out.c
	gcc -o /tmp/ethcc_test_out /tmp/ethcc_test_out.c
	/tmp/ethcc_test_out; echo "exit: $$?"

# 查看 v1 step10 生成的代码（通过 -t 参数查看生成的中间 C 代码）
.PHONY: show-gen
show-gen: $(V0_EXE)
	$(V0_EXE) $(STAGE2_DIR)/ethcc_v1_step10.ec -t

# 清理
.PHONY: clean
clean:
	rm -rf $(BUILD_DIR)

# 帮助
.PHONY: help
help:
	@echo "ethcc 自举编译器项目"
	@echo ""
	@echo "目标:"
	@echo "  make               编译 ethcc_v0 和最新 v1 step11"
	@echo "  make v1-step11     编译 v1 最新步骤"
	@echo "  make test-examples 运行所有示例测试"
	@echo "  make test-v1       运行 v1 各步骤测试"
	@echo "  make test-v1-compile  使用 v1-step11 编译 hello.ec"
	@echo "  make show-gen      查看 v0 生成的中间 C 代码"
	@echo "  make clean         清理构建产物"
