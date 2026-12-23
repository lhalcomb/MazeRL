import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

q_df = pd.read_csv("data/qlearning.csv")
sarsa_df = pd.read_csv("data/sarsa.csv")
esarsa_df = pd.read_csv("data/expected_sarsa.csv")

# Optimal episode reward G^*, max reward achieved across runs
optimal_reward = max(
    q_df["reward"].max(),
    sarsa_df["reward"].max(),
    esarsa_df["reward"].max(),
)

fig, axes = plt.subplots(1, 2, figsize=(12, 5))

for label, df in [("Q-Learning", q_df), ("SARSA", sarsa_df), ("Expected SARSA", esarsa_df)]:
    # Per-episode regret and cumulative regret
    regret = optimal_reward - df["reward"]
    cum_regret = np.cumsum(regret)
    
    # Plot 1: Cumulative Regret (flattens when optimal policy is learned)
    axes[0].plot(df["episode"], cum_regret, label=label, linewidth=2)
    
    # Plot 2: Rolling average of Episode Reward (smooths out exploration noise)
    rolling_reward = df["reward"].rolling(window=10, min_periods=1).mean()
    axes[1].plot(df["episode"], rolling_reward, label=label, linewidth=2)

axes[0].set_title("Cumulative Regret Over Episodes")
axes[0].set_xlabel("Episode")
axes[0].set_ylabel("Cumulative Regret")
axes[0].legend()
axes[0].grid(True, alpha=0.3)

axes[1].axhline(optimal_reward, color="black", linestyle="--", label="Optimal Return (G*)")
axes[1].set_title("Episode Return (10-Episode Rolling Mean)")
axes[1].set_xlabel("Episode")
axes[1].set_ylabel("Total Episode Reward")
axes[1].legend()
axes[1].grid(True, alpha=0.3)

plt.tight_layout()
plt.show()
